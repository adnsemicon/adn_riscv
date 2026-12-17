module unified_cache_mem #(
    parameter  type pmi_req_t        = logic,
    parameter  type pmi_rsp_t        = logic,
    parameter  int  ICACHE_DELAY_MIN = 0,
    parameter  int  ICACHE_DELAY_MAX = 1,
    parameter  int  DCACHE_LATENCY   = 2,
    localparam int  AW               = $bits(type (pmi_req_t.maddr)),
    localparam int  DW               = $bits(type (pmi_req_t.mwdata))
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

  if (DW == 32) begin
    always @(icache_addr_i) icache_data_o = u_dcache.u_mem.mem_core[icache_addr_i];
  end else if (DW == 64) begin
    always @(icache_addr_i) begin
      logic [1:0][31:0] data;
      data = u_dcache.u_mem.mem_core[icache_addr_i & 'hffff_ffff_ffff_fff8];
      case (icache_addr_i % 8)
        0: icache_data_o = data[0];
        4: icache_data_o = data[1];
        default: $fatal(1, "MISALIGNED ADDRESS REQUEST");
      endcase
    end
  end else begin
    initial $fatal(1, "MALFORMED DATAWIDTH");
  end

  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (~arst_ni) begin
      icache_gnt_o <= '0;
    end else begin
      icache_gnt_o <= !($urandom_range(ICACHE_DELAY_MIN, ICACHE_DELAY_MAX));
    end
  end

endmodule
