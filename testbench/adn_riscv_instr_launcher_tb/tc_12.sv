task automatic tc_012_clear_flush();
  instr_t items[NUM_SLOTS];
  instr_t fresh;
  bit ok;
  int launches_before_fresh;

  apply_reset();
  instr_out_ready_i = 1'b0;

  for (int i = 0; i < NUM_SLOTS; i++) begin
    items[i] = make_instr(byte'(70 + i), 1'b0, logic'(i), '0, 1'b0);

    drive_instr(items[i]);
  end

  tick();

  check("TC012_buffer_full_before_clear", instr_in_ready_o == 1'b0);

  // Clear the younger buffered instructions while preserving the selected oldest one.
  clear_i <= 1'b1;
  tick();
  clear_i <= 1'b0;

  // The selected oldest instruction remains; younger buffered instructions are flushed.
  repeat (3) tick();

  for (int i = 1; i < NUM_SLOTS; i++) resident[tag(items[i])] = 1'b0;

  check("TC012_oldest_preserved_after_clear", instr_out_valid_o === 1'b1);
  check("TC012_oldest_data_stable_after_clear", instr_out_o.pc === items[0].pc);
  $display("===================Value of instr_out_o: %h, items[0]: %h===================", instr_out_o, items[0]);
  check("TC012_input_ready_after_clear", instr_in_ready_o == 1'b1);
  check("TC012_nothing_launched_after_clear", g_launched_id_q.size() == 0);

  // Release the selected oldest instruction, then verify fresh input works and
  // none of the younger flushed instructions reappear.
  instr_out_ready_i <= 1'b1;
  wait_launch_count(1, 20, ok);
  check("TC012_oldest_launches_after_clear", ok && (g_launched_id_q[0] == byte'(tag(items[0]))));
  check("TC012_oldest_data_correct", ok && data_ok[tag(items[0])]);
  $display("===================Value of g_launched_id_q[0]: %0d, tag(items[0]): %0d===================", g_launched_id_q[0], tag(items[0]));

  fresh = make_instr(byte'(70 + NUM_SLOTS), 1'b0, 3'd7, '0, 1'b0);
  launches_before_fresh = g_launched_id_q.size();
  $display("--=======TC012_launches_before_fresh=================: %0d", launches_before_fresh);

  drive_instr(fresh);
  wait_launch_count(launches_before_fresh + 1, 20, ok);

  check("TC012_new_instruction_after_clear", ok);
  $display("--=======TC012_launches_before_fresh=================: %0d", g_launched_id_q.size());

  check("TC012_new_instruction_data_correct", ok && data_ok[tag(fresh)]);
  $display("===================Value of instr_out_o: %h, fresh: %h===================", instr_out_o, fresh);
  check("TC012_flushed_instructions_not_launched", g_launched_id_q.size() == 2);
  $display("--=======TC012_launches_after_fresh=================: %0d", g_launched_id_q.size());
endtask
