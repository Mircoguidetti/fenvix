module nvdla_mac(clk, rst_n, cfg_is_wg, cfg_reg_en, dat_actv_data, dat_actv_nz, dat_actv_pvld, wt_actv_data, wt_actv_nz, wt_actv_pvld, mac_out_data, mac_out_pvld);
input clk, rst_n, cfg_is_wg, cfg_reg_en; input [8*8-1:0] dat_actv_data; input [7:0] dat_actv_nz; input [7:0] dat_actv_pvld; input [63:0] wt_actv_data; input [7:0] wt_actv_nz, wt_actv_pvld; output [18:0] mac_out_data; output mac_out_pvld;
wire signed [17:0] mout_0, mout_1, mout_2, mout_3, mout_4, mout_5, mout_6, mout_7; reg [7:0] d1; 
`define M(i) assign mout_``i = ((wt_actv_pvld[i] & dat_actv_pvld[i] & wt_actv_nz[i] & dat_actv_nz[i]) ? $signed(wt_actv_data[8*i +: 8]) * $signed(dat_actv_data[8*i +: 8]) : 18'b0);
`M(0) `M(1) `M(2) `M(3) `M(4) `M(5) `M(6) `M(7)
reg [18:0] sum_out; always @(*) begin sum_out = $signed(mout_0) + $signed(mout_1) + $signed(mout_2) + $signed(mout_3) + $signed(mout_4) + $signed(mout_5) + $signed(mout_6) + $signed(mout_7); end
reg [18:0] s_d1, s_d2; reg p_d1, p_d2; wire pp_pvld_d0 = (dat_actv_pvld[0] & wt_actv_pvld[0]);
always @(posedge clk) begin if ((pp_pvld_d0) == 1'b1) begin s_d1 <= sum_out; end else if ((pp_pvld_d0) == 1'b0) begin end else begin s_d1 <= 'bx; end end
always @(posedge clk or negedge rst_n) begin if (!rst_n) p_d1 <= 1'b0; else p_d1 <= pp_pvld_d0; end always @(posedge clk or negedge rst_n) begin if (!rst_n) p_d2 <= 1'b0; else p_d2 <= p_d1; end
always @(posedge clk) begin if ((p_d1) == 1'b1) begin s_d2 <= s_d1; end else if ((p_d1) == 1'b0) begin end else begin s_d2 <= 'bx; end end assign mac_out_data = s_d2; assign mac_out_pvld = p_d2;
endmodule
