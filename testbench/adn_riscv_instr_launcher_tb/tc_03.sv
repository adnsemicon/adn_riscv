
  task automatic tc_003_depth_and_backpressure();
    instr_t items[NUM_SLOTS];
    bit     ok;
    apply_reset();
    instr_out_ready_i = 1'b0;  // hold output back so the buffer actually fills up

    for (int i = 0; i < NUM_SLOTS; i++)
      items[i] = make_instr(8'(10 + i), 1'b0, logic'(i), '0, 1'b0);

    foreach (items[i]) drive_instr(items[i]);

    // Buffer is at capacity, so input backpressure is expected.
    tick();
    check("TC003_full_backpressure", instr_in_ready_o == 1'b0);

    // Drain every slot in order.
    instr_out_ready_i <= 1'b1;
    wait_launch_count(NUM_SLOTS, 30, ok);
    check("TC003_all_drained", ok);
    ok = 1'b1;
    for (int i = 0; i < NUM_SLOTS; i++) begin
      instr_t exp_item;
      byte    got_id;
      byte    exp_id;
      exp_item = items[i];
      exp_id   = byte'(tag(exp_item));
      got_id   = g_launched_id_q[i];
      if (got_id != exp_id) ok = 1'b0;
    end
    check("TC003_drain_order_correct", ok);

    // buffer now empty -> in_ready should be back up
    check("TC003_ready_after_drain", instr_in_ready_o == 1'b1);
  endtask
  