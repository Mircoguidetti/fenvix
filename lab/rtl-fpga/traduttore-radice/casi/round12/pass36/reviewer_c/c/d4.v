// NVDLA-like retiming & csb style
module d4 (nvdla_core_clk, nvdla_core_rstn, dat_pvld, dat_prdy, dat_pd, wt_pd, wt_mask, cfg_proc, cfg_trunc, out_pvld, out_prdy, out_pd, sat_cnt);
parameter KMAC = 8;
input nvdla_core_clk, nvdla_core_rstn; input dat_pvld; output dat_prdy; input [KMAC*8-1:0] dat_pd, wt_pd; input [KMAC-1:0] wt_mask; input [1:0] cfg_proc; input [4:0] cfg_trunc; output out_pvld; input out_prdy; output [31:0] out_pd; output [31:0] sat_cnt;
reg [KMAC*8-1:0] dat_d1, wt_d1; reg [KMAC-1:0] m_d1; reg pvld_d1, pvld_d2, pvld_d3; reg signed [15:0] prod [0:KMAC-1]; reg signed [18:0] sum0, sum1; reg [31:0] out_pd; reg [31:0] sat_cnt;
wire rdy3 = out_prdy | ~pvld_d3; wire rdy2 = rdy3 | ~pvld_d2; wire rdy1 = rdy2 | ~pvld_d1; assign dat_prdy = rdy1; assign out_pvld = pvld_d3;
wire is_int8 = (cfg_proc == 2'b00); integer i;
always @(posedge nvdla_core_clk or negedge nvdla_core_rstn) begin
  if (!nvdla_core_rstn) begin pvld_d1 <= 1'b0; pvld_d2 <= 1'b0; pvld_d3 <= 1'b0; end
  else begin if (rdy1) pvld_d1 <= dat_pvld; if (rdy2) pvld_d2 <= pvld_d1; if (rdy3) pvld_d3 <= pvld_d2; end end
always @(posedge nvdla_core_clk) begin
  if ((dat_pvld & rdy1) == 1'b1) begin dat_d1 <= dat_pd; wt_d1 <= wt_pd; m_d1 <= wt_mask;
  end else if ((dat_pvld & rdy1) == 1'b0) begin end else begin dat_d1 <= 'bx; wt_d1 <= 'bx; end end
generate genvar g; for (g = 0; g < KMAC; g = g + 1) begin: MUL
  wire signed [7:0] a = dat_d1[g*8+7:g*8]; wire signed [7:0] b = wt_d1[g*8 +: 8]; wire signed [16:0] p = is_int8 ? a * b : $signed({1'b0,a}) * b;
  always @(posedge nvdla_core_clk) if (pvld_d1 & rdy2) prod[g] <= m_d1[g] ? p[15:0] : 16'b0;
end endgenerate
reg signed [18:0] s0, s1;
always @(prod[0] or prod[1] or prod[2] or prod[3] or prod[4] or prod[5] or prod[6] or prod[7]) begin s0 = 0; s1 = 0; for (i = 0; i < KMAC/2; i = i+1) begin s0 = s0 + prod[i]; s1 = s1 + prod[i+KMAC/2]; end end
wire signed [19:0] tot = s0 + s1; wire signed [31:0] sh = {tot, 12'b0} >>> cfg_trunc; wire guide = |cfg_trunc ? sh[0] : 1'b0; wire signed [31:0] rnd = $signed({{12{sh[31]}},sh[31:12]}) + $signed({1'b0,sh[11]});
wire of = (rnd > 32'sd32767) | (rnd < -32768);
always @(posedge nvdla_core_clk or negedge nvdla_core_rstn) if (!nvdla_core_rstn) begin out_pd <= {32{1'b0}}; sat_cnt <= 32'b0; end else begin
  if (pvld_d2 & rdy3) begin out_pd <= of ? {rnd[31], {31{~rnd[31]}}} >> 16 : rnd; if (of & ~(&sat_cnt)) sat_cnt <= sat_cnt + 1; end end
//synopsys translate_off
`ifndef SYNTHESIS
 `ifdef ASSERT_ON
  nv_assert_no_x a(1);
 `endif
`endif
//synopsys translate_on
endmodule
