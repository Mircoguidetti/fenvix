// Vitis HLS style
`timescale 1 ns / 1 ps
(* CORE_GENERATION_INFO="x" *)
module dot_mul_16s_16s_32_1_1(din0, din1, dout); parameter ID = 1; parameter NUM_STAGE = 0; parameter din0_WIDTH = 14; parameter din1_WIDTH = 12; parameter dout_WIDTH = 26; input [din0_WIDTH-1:0] din0; input [din1_WIDTH-1:0] din1; output [dout_WIDTH-1:0] dout; wire signed [dout_WIDTH-1:0] tmp_product; assign tmp_product = $signed(din0) * $signed(din1); assign dout = tmp_product; endmodule
module dot_buf_RAM_AUTO_1R1W (address0, ce0, we0, d0, q0, reset, clk); parameter DataWidth = 16; parameter AddressWidth = 5; parameter AddressRange = 20;
 input [AddressWidth-1:0] address0; input ce0, we0; input [DataWidth-1:0] d0; output reg [DataWidth-1:0] q0; input reset, clk; (* ram_style = "auto" *) reg [DataWidth-1:0] ram[0:AddressRange-1];
 always @(posedge clk) begin if (ce0) begin if (we0) ram[address0] <= d0; q0 <= ram[address0]; end end endmodule
module dot (ap_clk, ap_rst, ap_start, ap_done, ap_idle, ap_ready, x_dout, x_empty_n, x_read, y_TDATA, y_TVALID, y_TREADY, n, ap_return);
 parameter ap_ST_fsm_state1 = 4'd1; parameter ap_ST_fsm_pp0 = 4'd2; parameter ap_ST_fsm_state5 = 4'd4; parameter ap_ST_fsm_state6 = 4'd8;
 input ap_clk, ap_rst, ap_start; output ap_done, ap_idle, ap_ready; input [15:0] x_dout; input x_empty_n; output x_read; output [31:0] y_TDATA; output y_TVALID; input y_TREADY; input [4:0] n; output [31:0] ap_return;
 reg ap_done; reg ap_idle; reg ap_ready; reg x_read;
 (* fsm_encoding = "none" *) reg [3:0] ap_CS_fsm; wire ap_CS_fsm_state1; wire ap_CS_fsm_pp0_stage0; wire ap_CS_fsm_state6;
 reg ap_enable_reg_pp0_iter0; reg ap_enable_reg_pp0_iter1; reg ap_enable_reg_pp0_iter2; reg [4:0] i_reg; reg [0:0] icmp_reg, icmp_r1; reg [31:0] acc; wire [31:0] mul; reg [15:0] xr; wire [15:0] bq; reg [31:0] return_preg; reg ap_block_pp0; reg [3:0] ap_NS_fsm; reg yv; reg [31:0] yd;
 initial begin #0 ap_CS_fsm = 4'd1; #0 ap_enable_reg_pp0_iter0 = 1'b0; #0 ap_enable_reg_pp0_iter1 = 1'b0; #0 ap_enable_reg_pp0_iter2 = 1'b0; #0 return_preg = 32'd0; end
 dot_buf_RAM_AUTO_1R1W #(.DataWidth(16), .AddressRange(32), .AddressWidth(5)) buf_U(.clk(ap_clk), .reset(ap_rst), .address0(i_reg), .ce0(x_read), .we0(x_read), .d0(x_dout), .q0(bq));
 dot_mul_16s_16s_32_1_1 #(.ID(1), .NUM_STAGE(1), .din0_WIDTH(16), .din1_WIDTH(16), .dout_WIDTH(32)) mul_U(.din0(xr), .din1(bq), .dout(mul));
 wire [0:0] cond = (i_reg == n) ? 1'b1 : 1'b0;
 always @(*) ap_block_pp0 = ((ap_enable_reg_pp0_iter0 == 1'b1) & (cond == 1'd0) & (x_empty_n == 1'b0));
 always @(posedge ap_clk) begin if (ap_rst == 1'b1) ap_CS_fsm <= ap_ST_fsm_state1; else ap_CS_fsm <= ap_NS_fsm; end
 always @(posedge ap_clk) begin if (ap_rst == 1'b1) ap_enable_reg_pp0_iter0 <= 1'b0; else begin if ((1'b0 == ap_block_pp0) & (cond == 1'd1) & (1'b1 == ap_CS_fsm_pp0_stage0)) ap_enable_reg_pp0_iter0 <= 1'b0; else if ((ap_start == 1'b1) & (1'b1 == ap_CS_fsm_state1)) ap_enable_reg_pp0_iter0 <= 1'b1; end end
 always @(posedge ap_clk) begin if (ap_rst == 1'b1) begin ap_enable_reg_pp0_iter1 <= 1'b0; ap_enable_reg_pp0_iter2 <= 1'b0; end else if (1'b0 == ap_block_pp0) begin ap_enable_reg_pp0_iter1 <= ap_enable_reg_pp0_iter0; ap_enable_reg_pp0_iter2 <= ap_enable_reg_pp0_iter1; end end
 always @(posedge ap_clk) begin if ((ap_start == 1'b1) & (1'b1 == ap_CS_fsm_state1)) begin i_reg <= 5'd0; acc <= 32'd0; end else if (1'b0 == ap_block_pp0) begin if ((cond == 1'd0) & ap_enable_reg_pp0_iter0) i_reg <= i_reg + 5'd1; if (ap_enable_reg_pp0_iter1 & (icmp_reg == 1'd0)) acc <= $signed(mul) + $signed(acc); end end
 always @(posedge ap_clk) if ((1'b0 == ap_block_pp0) & (1'b1 == ap_CS_fsm_pp0_stage0)) begin icmp_reg <= cond; icmp_r1 <= icmp_reg; xr <= x_dout; end
 always @(posedge ap_clk) begin if (ap_rst == 1'b1) return_preg <= 32'd0; else if (1'b1 == ap_CS_fsm_state6) return_preg <= acc; end
 always @(*) begin if ((1'b0 == ap_block_pp0) & (cond == 1'd0) & (ap_enable_reg_pp0_iter0 == 1'b1)) x_read = 1'b1; else x_read = 1'b0; end
 always @(*) begin if ((1'b1 == ap_CS_fsm_state6) & (y_TREADY | ~yv)) begin ap_done = 1'b1; ap_ready = 1'b1; end else begin ap_done = 1'b0; ap_ready = 1'b0; end ap_idle = (ap_start == 1'b0) & (1'b1 == ap_CS_fsm_state1); end
 always @(posedge ap_clk) if (ap_rst) begin yv <= 0; yd <= 'bx; end else if (ap_done) begin yv <= 1; yd <= acc; end else if (y_TREADY) yv <= 0;
 always @(*) begin case (ap_CS_fsm) ap_ST_fsm_state1: ap_NS_fsm = ap_start ? ap_ST_fsm_pp0 : ap_ST_fsm_state1; ap_ST_fsm_pp0: if (~ap_enable_reg_pp0_iter0 & ~ap_enable_reg_pp0_iter1 & ap_enable_reg_pp0_iter2 & ~ap_block_pp0) ap_NS_fsm = ap_ST_fsm_state5; else ap_NS_fsm = ap_ST_fsm_pp0; ap_ST_fsm_state5: ap_NS_fsm = ap_ST_fsm_state6; ap_ST_fsm_state6: ap_NS_fsm = ap_done ? ap_ST_fsm_state1 : ap_ST_fsm_state6; default: ap_NS_fsm = 'bx; endcase end
 assign ap_CS_fsm_state1 = ap_CS_fsm[32'd0]; assign ap_CS_fsm_pp0_stage0 = ap_CS_fsm[32'd1]; assign ap_CS_fsm_state6 = ap_CS_fsm[32'd3]; assign ap_return = return_preg; assign y_TDATA = yd; assign y_TVALID = yv;
endmodule
