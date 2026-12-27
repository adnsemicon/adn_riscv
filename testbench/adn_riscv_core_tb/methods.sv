// LOAD SYMBOL FILE
function automatic void load_symbols(string filename);
  int file, r;
  string line;
  string key;
  int value;

  file = $fopen(filename, "r");
  if (file == 0) begin
    $fatal(1, " [FATAL] Could not open file %s", filename);
  end

  while (!$feof(
      file
  )) begin
    r = $fgets(line, file);
    if (r != 0) begin
      r = $sscanf(line, "%h %*s %s", value, key);
      if (r == 2) begin
        sym[key] = value;
      end
    end
  end
  if (`DEBUG) begin
    $display(" [DEBUG] Loaded symbols:");
    foreach (sym[key]) begin
      $display(" [DEBUG]   0x%08x %s", sym[key], key);
    end
  end
  $fclose(file);
endfunction

// LOAD PROGRAM
task automatic load_program(string filename);
  automatic bit [7:0] bmem[int];
  bmem.delete();
  $readmemh(filename, bmem);
  foreach (bmem[i]) u_cache.write_8(i, bmem[i]);
endtask

task automatic wait_invalids(input int cnt = 64);
  int x = 0;
  while (x < cnt) begin
    x++;
    do @(posedge clk); while (`CORE.exe_task_valid !== 1 || `CORE.exe_task_ready !== 1);
    if (`CORE.exe_task.op != adn_riscv_pkg::INVALID_INSTRUCTION) x = 0;
  end
endtask

task automatic load_refs();

  int                fd;
  string             file;
  string             line;
  int                status;

  logic   [XLEN-1:0] xlog;
  logic   [FLEN-1:0] flog;
  mlogs_t            mlog;

  // REGS
  for (int i = 1; i < 64; i++) begin
    $sformat(file, "commits/%s%0d_commits", (i < 32 ? "x" : "f"), i % 32);
    fd = $fopen(file, "r");

    if (fd == 0) begin
      $fatal(1, "Error: Could not open file '%s'", file);
    end

    while (!$feof(
        fd
    )) begin
      if ($fgets(line, fd)) begin
        if (i < 32) status = $sscanf(line, "%h", xlog);
        else status = $sscanf(line, "%h", flog);
        if (status == 1) begin
          if (i < 32) xlogs[i].push_back(xlog);
          else flogs[i%32].push_back(flog);
        end else begin
          $display("%s contrains unorganized texts: %s", file, line);
        end
      end
    end

    if (`DEBUG > 0)
      $display(
          "%s%0d : %0d commits",
          ((i < 32) ? "x" : "f"),
          (i % 32),
          ((i < 32) ? xlogs[i].size() : flogs[i%32].size())
      );

    $fclose(fd);
  end

  // MEM
  begin
    fd = $fopen("commits/memory", "r");
    if (fd == 0) begin
      $fatal(1, "Error: Could not open file 'commits/memory'");
    end

    while (!$feof(
        fd
    )) begin
      if ($fgets(line, fd)) begin
        status = $sscanf(line, "%h %h %h", mlog.addr, mlog.size, mlog.data);
        if (status == 3) begin
          mlogs.push_back(mlog);
        end else begin
          $display("'commits/memory' contrains unorganized texts: %s", line);
        end
      end
    end
    $fclose(fd);
  end

  if (`DEBUG > 0) $display("mem : %0d commits", mlogs.size());

endtask

function automatic logic [DW-1:0] lanes_to_mask(input logic [DW/8-1:0] strb);
  logic [DW-1:0] mask;
  mask = '0;
  for (int b = 0; b < (DW / 8); b++) begin
    if (strb[b]) mask[b*8+:8] = 8'hFF;
  end
  return mask;
endfunction

function automatic longint get_commits();
  foreach (xlogs[i]) get_commits += xlogs[i].size();
  foreach (flogs[i]) get_commits += flogs[i].size();
  get_commits += mlogs.size();
  return get_commits;
endfunction
