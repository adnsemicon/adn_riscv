/*

TC_015 : Same-rd instructions with no RAW read dependency

Up to four instructions all target the SAME destination register, but none of
them actually *reads* that register (reg_reqs = 0 for all), so there is no
RAW dependency between any pair of them per the launcher's own hazard
definition (reg_reqs bit vs. an older resident rd). This is deliberately
different from TC_005 / TC_009, which both hinge on an explicit
reg_reqs-vs-older-rd match: here we're checking that in-order dispatch is
driven purely by program order / injection sequence, and that matching rd
values alone never trips a spurious hazard nor gets treated as a shortcut
for out-of-order bypass.

The number of instructions driven is min(4, NUM_SLOTS). The output is held
stalled while loading, so the launcher can only accept NUM_SLOTS instructions;
driving more than that would block forever on instr_in_ready_o. Requires
NUM_SLOTS >= 2 (i.e. NOS >= 1) so that at least two same-rd instructions are
compared.

Author : Md Sakhawat Hossain Sabbir
Date   : 2026-09-10
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

task automatic tc_015_same_rd_no_raw_ordering();
  instr_t t;
  bit     ok;
  int     pre_viol;
  int     n;
  int     n_instr;
  bit     order_ok;
  byte    ids[4];

  ids[0] = 8'd21;
  ids[1] = 8'd22;
  ids[2] = 8'd23;
  ids[3] = 8'd24;

  // Only as many instructions as the launcher can hold while the output is stalled.
  n_instr = (NUM_SLOTS < 4) ? NUM_SLOTS : 4;

  apply_reset();
  instr_out_ready_i <= 1'b0;  // hold output stalled while we load up several same-rd instrs
  tick();

  pre_viol = g_hazard_violations;

  for (int i = 0; i < n_instr; i++) begin
    t = make_instr(ids[i], 1'b0, 3'd2, '0, 1'b0);  // every one targets rd=2, none REQUESTS rd=2
    drive_instr(t);
  end

  instr_out_ready_i <= 1'b1;

  wait_launch_count(g_launched_id_q.size() + n_instr, n_instr * HANDSHAKE_TIMEOUT, ok);
  check("tc015_all_drained", ok);

  if (ok) begin
    n = g_launched_id_q.size();
    // launch order must exactly match injection order - purely FIFO, not
    // influenced one way or the other by every instruction sharing an rd.
    order_ok = 1'b1;
    for (int i = 0; i < n_instr; i++) begin
      if (g_launched_id_q[n-n_instr+i] != ids[i]) order_ok = 1'b0;
    end
    check("tc015_launch_order_preserved", order_ok);
  end

  for (int i = 0; i < n_instr; i++) begin
    check($sformatf("tc015_data_ok_id%0d", ids[i]), data_ok[ids[i]]);
  end

  check("tc015_no_spurious_hazard_violation", g_hazard_violations == pre_viol);
endtask
