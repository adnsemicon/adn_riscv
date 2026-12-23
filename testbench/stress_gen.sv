/*

| TEST CASE | DATE       | AUTHOR          | DESCRIPTION                                           |
|-----------|------------|-----------------|-------------------------------------------------------|  
| TC_001    | 2026-12-22 | Foez Ahmed | Test case description goes here                       |
| TC_002    | 2026-12-22 | Foez Ahmed | Test case description goes here                       |

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-22 | Foez Ahmed | Initial version                                        |
| 1.0      | 2026-12-22 | Foez Ahmed | Stable release                                         |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

/*
|              ____ _       _           _  __     __         _       _     _                       |
|             / ___| | ___ | |__   __ _| | \ \   / /_ _ _ __(_) __ _| |__ | | ___  ___             |
|            | |  _| |/ _ \| '_ \ / _` | |  \ \ / / _` | '__| |/ _` | '_ \| |/ _ \/ __|            |
|            | |_| | | (_) | |_) | (_| | |   \ V / (_| | |  | | (_| | |_) | |  __/\__ \            |
|             \____|_|\___/|_.__/_\__,_|_|    \_/ \__,_|_| _|_|\__,_|_.__/|_|\___||___/            |
|                       ( _ )   |  ___|   _ _ __   ___| |_(_) ___  _ __  ___                       |
|                       / _ \/\ | |_ | | | | '_ \ / __| __| |/ _ \| '_ \/ __|                      |
|                      | (_>  < |  _|| |_| | | | | (__| |_| | (_) | | | \__ \                      |
|                       \___/\/ |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/                      |

+===============+=========+========================================================================+
| Macro         | Type    | Description                                                            |
+===============+=========+========================================================================+
| `PASSED_CASES | longint | Counter for the number of passed test cases                            |
+---------------+---------+------------------------------------------------------------------------+
| `FAILED_CASES | longint | Counter for the number of failed test cases                            |
+---------------+---------+------------------------------------------------------------------------+
| `TOP          | string  | Name of the top module being simulated                                 |
+---------------+---------+------------------------------------------------------------------------+
| `TEST         | string  | Name of the test being executed, can be set via command line argument  |
|               |         | `TEST` (default `"default"`)                                           |
+---------------+---------+------------------------------------------------------------------------+
| `COUNT        | int     | Number of test iterations to run, can be set via command line argument |
|               |         | `COUNT` (default `1`)                                                  |
+---------------+---------+------------------------------------------------------------------------+
| `VCD          | int     | Flag to indicate whether to generate VCD file, can be set via command  |
|               |         | line argument `VCD` (default `0`)                                      |
+---------------+---------+------------------------------------------------------------------------+
| `DEBUG        | int     | Flag to indicate whether to enable debug mode, can be set via command  |
|               |         | line argument `DEBUG` (default `0`)                                    |
+---------------+---------+------------------------------------------------------------------------+


`NOTE_CASE(__RESULT__, __DEBUG__, (__MESSAGE__))

Arguments:

  * __RESULT__ (required): The condition you're checking (e.g., out == expected).

  * __DEBUG__ (optional): A verbosity threshold for printing passing results.

  * __MESSAGE__ (optional): Extra text/formatting to include in the log. The extra parentheses
    around (__MESSAGE__) usually mean you can pass a $display-style format string with arguments.
    Because arguments are positional, you must include __DEBUG__ if you pass __MESSAGE__.

What happens at runtime:

  * When __RESULT__ is true: It increments `PASSED_CASES. It prints a green PASS line with the
    current simulation time ($realtime) only if __DEBUG__ <= DEBUG` (so lower numbers print at lower
    verbosity, while higher numbers stay quiet unless you turn up global debug logging).

  * When __RESULT__ is false: It increments `FAILED_CASES and always prints a red FAIL line with
  $realtime, regardless of the debug level.

Example usage:
  1. Result only
  `NOTE_CASE(data_out == expected);

  2. Result + debug level (prints PASS only if global `DEBUG >= 2)
  `NOTE_CASE(data_out == expected, 2);

  3. Result + debug level + custom message (__DEBUG__ is required here)
  `NOTE_CASE(data_out == expected, 1, ("Mismatch at addr %0h: got %0h", addr, data_out));

*/

module stress_gen;

  `TESTBENCH_SETUP

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // IMPORTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TYPEDEFS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // INTERFACES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // CLASSES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // RTLS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // METHODS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PROCEDURALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin  // main initial

    int fd;
    int rd;
    int rs1;
    int imm12;
    int imm12u;
    int imm20u;
    longint imm64;

    #1ns;

    fd = $fopen($sformatf("../asm/stress_%s.S", `TEST), "w");

    $fdisplay(fd, ".align 2\n.global _start\n_start:");

    repeat (`COUNT) begin
      rd = $urandom_range(0, 31);
      rs1 = $urandom_range(0, 31);
      imm12 = $urandom_range(0, 'h0FFF) - 'h0800;
      imm20u = $urandom_range(0, 'h0FFFFF);
      imm64 = {$urandom, $urandom};

      case (`TEST)

        "lui", "auipc": begin
          $fdisplay(fd, "    lui x%0d, %0d", rd, imm20u);
        end

        "addi", "slti", "andi", "ori", "xori": begin
          $fdisplay(fd, "\n    li x%0d, 0x%16h", rs1, imm64);
          $fdisplay(fd, "    %s x%0d, x%0d, %0d", `TEST, rd, rs1, imm12);
        end

        "sltiu": begin
          $fdisplay(fd, "\n    li x%0d, 0x%16h", rs1, $urandom_range(0, 'h0FFF));
          $fdisplay(fd, "    %s x%0d, x%0d, %0d", `TEST, rd, rs1, imm12);
        end

        default: $fatal(1, "Hamain nai pata");

      endcase
    end

    $fclose(fd);

    `NOTE_CASE(1, 1)

    $finish;

  end

endmodule
