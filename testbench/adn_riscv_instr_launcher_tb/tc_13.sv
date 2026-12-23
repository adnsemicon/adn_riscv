task automatic tc_013_clear_while_output_stalled();
  instr_t a;
  instr_t b;
  instr_t fresh;
  bit ok;
  int launches_before_fresh;

  apply_reset();

  instr_out_ready_i = 1'b0;

  a = make_instr(8'd80, 1'b0, 3'd1, '0, 1'b0);

  b = make_instr(8'd81, 1'b0, 3'd2, '0, 1'b0);

  drive_instr(a);
  drive_instr(b);

  repeat (3) tick();

  check("TC013_valid_held_while_stalled", instr_out_valid_o === 1'b1);
  check("TC013_oldest_data_stable_while_stalled", instr_out_o.pc === a.pc);

  check("TC013_no_launch_before_clear", g_launched_id_q.size() == 0);

  // Flush while stalled.
  clear_i <= 1'b1;
  tick();
  clear_i <= 1'b0;

  repeat (2) tick();

  resident[tag(b)] = 1'b0;
  check("TC013_oldest_preserved_after_clear", instr_out_valid_o === 1'b1);
  check("TC013_oldest_data_stable_after_clear", instr_out_o.pc === a.pc);

  // Release the selected oldest instruction and ensure the younger one stays flushed.
  instr_out_ready_i <= 1'b1;
  wait_launch_count(1, 20, ok);
  check("TC013_oldest_launches_after_clear", ok && (g_launched_id_q[0] == byte'(tag(a))));
  check("TC013_oldest_data_correct", ok && data_ok[tag(a)]);
  check("TC013_flushed_instruction_not_launched", g_launched_id_q.size() == 1);

  fresh = make_instr(8'd82, 1'b0, 3'd3, '0, 1'b0);
  launches_before_fresh = g_launched_id_q.size();
  drive_instr(fresh);
  wait_launch_count(launches_before_fresh + 1, 20, ok);
  check("TC013_post_clear_instruction_launches", ok);
  check("TC013_post_clear_data_correct", ok && data_ok[tag(fresh)]);
endtask
