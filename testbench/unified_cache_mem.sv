module unified_cache_mem #(
    parameter  type pmi_req_t           = logic,
    parameter  type pmi_rsp_t           = logic,
    parameter  int  ICACHE_MISS_PERCENT = 0,
    parameter  int  DCACHE_LATENCY      = 2,
    localparam int  AW                  = $bits(type (pmi_req_t.maddr)),
    localparam int  DW                  = $bits(type (pmi_req_t.mwdata)),
    localparam int  BYTE_IDX_W          = $clog2(DW / 8)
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

  initial begin
    u_dcache.u_mem.mem_core['h000100b0] = 'h0000000012345678;
    u_dcache.u_mem.mem_core['h000100b8] = 'hff8f0f1300000f17;
    u_dcache.u_mem.mem_core['h000100c0] = 'hff4f8f9300000f97;
    u_dcache.u_mem.mem_core['h000100c8] = 'h001fa023000f2083;
  end

  if (DW != 32 && DW != 64) begin : g_fatal
    initial $fatal(1, "MALFORMED DATAWIDTH");
  end

  function automatic logic [7:0] read_8(input bit [AW-1:0] addr);
    bit [        AW-1:0] word_addr;
    bit [BYTE_IDX_W-1:0] byte_off;
    word_addr = addr[AW-1:BYTE_IDX_W];
    byte_off  = addr[BYTE_IDX_W-1:0];
    if (u_dcache.u_mem.mem_core.exists(word_addr)) begin
      return u_dcache.u_mem.mem_core[word_addr][byte_off*8+:8];
    end else begin
      return 'x;
    end
  endfunction

  function automatic logic [15:0] read_16(input bit [AW-1:0] addr);
    return {read_8(addr + 1), read_8(addr)};
  endfunction

  function automatic logic [31:0] read_32(input bit [AW-1:0] addr);
    return {read_16(addr + 2), read_16(addr)};
  endfunction

  function automatic logic [63:0] read_64(input bit [AW-1:0] addr);
    return {read_32(addr + 4), read_32(addr)};
  endfunction

  function automatic void write_8(input bit [AW-1:0] addr, input logic [7:0] data);
    bit   [        AW-1:0] word_addr;
    bit   [BYTE_IDX_W-1:0] byte_off;
    logic [        DW-1:0] word;
    word_addr = addr[AW-1:BYTE_IDX_W];
    byte_off = addr[BYTE_IDX_W-1:0];
    word = u_dcache.u_mem.mem_core.exists(word_addr) ? u_dcache.u_mem.mem_core[word_addr] : 'x;
    word[byte_off*8+:8] = data;
    u_dcache.u_mem.mem_core[word_addr] = word;
    ->u_dcache.u_mem.write_happened;
  endfunction

  function automatic void write_16(input bit [AW-1:0] addr, input logic [15:0] data);
    write_8(addr, data[7:0]);
    write_8(addr + 1, data[15:8]);
  endfunction

  function automatic void write_32(input bit [AW-1:0] addr, input logic [31:0] data);
    write_16(addr, data[15:0]);
    write_16(addr + 2, data[31:16]);
  endfunction

  function automatic void write_64(input bit [AW-1:0] addr, input logic [63:0] data);
    write_32(addr, data[31:0]);
    write_32(addr + 4, data[63:32]);
  endfunction

  always @(u_dcache.u_mem.write_happened or icache_addr_i) icache_data_o = read_32(icache_addr_i);

  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (~arst_ni) begin
      icache_gnt_o <= '0;
    end else begin
      randcase
        ICACHE_MISS_PERCENT: icache_gnt_o <= '0;
        (100 - ICACHE_MISS_PERCENT): icache_gnt_o <= '1;
      endcase
    end
  end

  initial begin
    if (!(ICACHE_MISS_PERCENT inside {[0 : 100]})) begin
      $fatal(1, "INVALID MISS CONFIGURATION");
    end
  end

endmodule
