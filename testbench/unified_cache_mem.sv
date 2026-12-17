module unified_cache_mem #(
    parameter  type pmi_req_t      = logic,
    parameter  type pmi_rsp_t      = logic,
    parameter       DCACHE_LATENCY = 2,
    localparam int  AW             = $bits(type (pmi_req_t.maddr))
) (
    input logic arst_ni,
    input logic clk_i,

    input logic [AW-1:0] icache_addr_i,
    input logic          icache_req_i,

    output logic [31:0] icache_data_o,
    output logic        icache_gnt_o,

    input  pmi_req_t dcache_pmi_req_i,
    output pmi_rsp_t dcache_pmi_rsp_o
);

  `include "adn_riscv_core_tb/icache_mimic.sv"

adn_common_pmi_mem #(
      .pmi_req_t(pmi_req_t),
      .pmi_rsp_t(pmi_rsp_t),
      .LATENCY  (DCACHE_LATENCY)
  ) u_dcache (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),
      .req_i  (dcache_pmi_req_i),
      .rsp_o  (dcache_pmi_rsp_o)
  );

endmodule
