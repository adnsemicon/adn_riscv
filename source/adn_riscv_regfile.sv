/*

### Purpose
This module implements a parameterized RISC-V register file supporting multiple read and write
ports, optional register locking mechanisms, and configurable data widths. It provides asynchronous
reset capabilities and handles transparent read-after-write behavior via internal combinatorial 
forwarding logic.

### Use Case
The `adn_riscv_regfile` is designed to serve as the primary architectural state storage in a RISC-V
processor pipeline. Its primary use cases include:
- **General Purpose Register (GPR) File:** Providing high-speed access for integer arithmetic units.
- **Pipeline Integration:** Supporting multiple read/write ports to facilitate concurrent
instruction dispatch and write-back.
- **Hazard Management:** Utilizing internal combinatorial forwarding to ensure that read operations 
immediately reflect pending writes within the same cycle.
- **Resource Locking:** Enabling atomic operations or synchronization primitives by tracking
register availability via the optional locking mechanism.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-08-14 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-08-14 | Foez Ahmed      | Stable release                                         |
| 1.1      | 2026-08-15 | Foez Ahmed      | Added optional output pipelining feature               |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

module adn_riscv_regfile #(
    parameter int  NUM_ZERO   = 1,
    parameter bit  OUTPUT_PL  = 0,
    parameter bit  LOCKS_EN   = 1,
    parameter int  NUM_RD     = adn_riscv_pkg::generic_NUM_RD,
    parameter int  NUM_RS     = adn_riscv_pkg::generic_NUM_RS,
    parameter int  NUM_REG    = adn_riscv_pkg::generic_NUM_REG,
    parameter int  DATA_WIDTH = adn_riscv_pkg::generic_DATA_WIDTH,
    parameter type ridx_t     = adn_riscv_pkg::generic_ridx_t,
    parameter type data_t     = adn_riscv_pkg::generic_data_t,
    parameter type locks_t    = adn_riscv_pkg::generic_locks_t
) (
    input logic arst_ni,  // Asynchronous reset, active low
    input logic clk_i,    // System clock

    input  ridx_t [NUM_RS-1:0] rs_addr_i,  // Read source addresses
    output data_t [NUM_RS-1:0] rs_data_o,  // Read source data outputs

    input ridx_t [NUM_RD-1:0] rd_addr_i,  // Write destination addresses
    input data_t [NUM_RD-1:0] rd_data_i,  // Write destination data inputs
    input logic  [NUM_RD-1:0] rd_we_i,    // Write enable signals

    input  ridx_t  [NUM_RD-1:0] rl_addr_i,  // Register lock addresses
    input  logic   [NUM_RD-1:0] rl_en_i,    // Register lock enable signals
    output locks_t              locks_o     // Current lock status vector
);

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic [NUM_REG-1:0][DATA_WIDTH-1:0] regs;  // Register file storage array
  logic [NUM_REG-1:0][DATA_WIDTH-1:0] regs_next;  // Next state for register file

  if (LOCKS_EN) begin : gen_locks
    logic [NUM_REG-1:0] r;  // Current lock status register
    logic [NUM_REG-1:0] w;  // Next lock status logic
    logic [NUM_REG-1:0] x;  // Next lock status logic
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  if (OUTPUT_PL)  // Read port logic without forwarding
    always_comb foreach (rs_data_o[i]) rs_data_o[i] = regs[rs_addr_i[i]];
  else  // Read port logic with forwarding support
    always_comb foreach (rs_data_o[i]) rs_data_o[i] = regs_next[rs_addr_i[i]];

  // Write port logic for register updates
  always_comb begin
    regs_next = regs;
    foreach (rd_data_i[i]) begin
      // Skip zero register (index 0)
      for (int j = NUM_ZERO; j < NUM_REG; j++) begin
        if ((j == rd_addr_i[i]) && rd_we_i[i]) begin
          regs_next[j] = rd_data_i[i];
        end
      end
    end
  end

  // Register locking logic
  if (LOCKS_EN) begin
    always_comb begin

      gen_locks.w = gen_locks.r;

      // Clear lock on write-back
      foreach (rd_data_i[i]) begin
        for (int j = 0; j < NUM_ZERO; j++) begin
          gen_locks.w[j] = '0;
        end
        for (int j = NUM_ZERO; j < NUM_REG; j++) begin
          if ((j == rd_addr_i[i]) && rd_we_i[i]) begin
            gen_locks.w[j] = '0;
          end
        end
      end

      // Set lock on request
      foreach (rl_addr_i[i]) begin
        for (int j = NUM_ZERO; j < NUM_REG; j++) begin
          if ((j == rl_addr_i[i]) && rl_en_i[i]) begin
            gen_locks.x[j] = '1;
          end else begin
            gen_locks.x[j] = gen_locks.w[j];
          end
        end
      end

    end
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Register file state update
  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (~arst_ni) regs <= '0;
    else regs <= regs_next;
  end

  // Lock status state update: Synchronizes the pending lock vector (w) to the 
  // architectural lock register (r) on the rising clock edge, or resets to 
  // zero on asynchronous reset. Provides either registered or combinatorial 
  // output based on the OUTPUT_PL configuration.
  if (LOCKS_EN) begin
    // Update the architectural lock register on clock edge or reset
    always_ff @(posedge clk_i or negedge arst_ni) begin
      if (~arst_ni) gen_locks.r <= '0;
      else gen_locks.r <= gen_locks.x;
    end
    // Select between registered (pipelined) or combinatorial (forwarded) lock status
    if (OUTPUT_PL) always_comb locks_o = gen_locks.r;
    else always_comb locks_o = gen_locks.w;
  end else begin
    // If locking is disabled, drive lock output to zero
    always_comb locks_o = '0;
  end

`ifdef SIMULATION
  final begin
    for (int i = 0; i < NUM_REG; i++) begin
      string nm;
      if (i inside {[0 : 31]}) nm = "x";
      else nm = "f";
      $display("\033[0;35m%s%0d\t: 0x%0h (%0d)\033[0m", nm, (i & 'h1F), regs[i], regs[i]);
    end
  end
`endif

endmodule
