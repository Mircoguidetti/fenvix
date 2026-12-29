`timescale 1 ns / 1 ps
module hls_mul_16s_16s_32_1_1(din0, din1, dout); parameter ID = 1; parameter NUM_STAGE = 0; parameter din0_WIDTH = 14; parameter din1_WIDTH = 12; parameter dout_WIDTH = 26; input [din0_WIDTH - 1 : 0] din0; input [din1_WIDTH - 1 : 0] din1; output [dout_WIDTH - 1 : 0] dout; wire signed [dout_WIDTH - 1 : 0] tmp_product; assign tmp_product = $signed(din0) * $signed(din1); assign dout = tmp_product; endmodule
module hls (clk, ap_rst, ap_start, ap_done, ap_idle, ap_ready, a_address0, a_ce0, a_q0, b_q0, ap_return);
parameter ap_ST_fsm_state1 = 4'd1; parameter ap_ST_fsm_pp0_stage0 = 4'd2; parameter ap_ST_fsm_state4 = 4'd4; parameter ap_ST_fsm_state5 = 4'd8;
input clk; input ap_rst; input ap_start; output ap_done; output ap_idle; output ap_ready; output [3:0] a_address0; output a_ce0; input [15:0] a_q0; input [15:0] b_q0; output [31:0] ap_return;
reg ap_done; reg ap_idle; reg ap_ready; reg a_ce0;
(* fsm_encoding = "none" *) reg [3:0] ap_CS_fsm; wire ap_CS_fsm_state1; reg [4:0] i_reg_80; reg signed [31:0] acc_reg_91; wire [0:0] icmp_ln10_fu_102_p2; reg [0:0] icmp_ln10_reg_139; wire ap_CS_fsm_pp0_stage0; reg ap_enable_reg_pp0_iter0; reg ap_enable_reg_pp0_iter1; reg ap_enable_reg_pp0_iter2; wire ap_block_pp0_stage0_subdone; reg ap_condition_pp0_exit_iter0_state2; wire [4:0] i_1_fu_108_p2; wire [31:0] m; reg signed [31:0] mul_reg; reg [0:0] icmp1; wire ap_CS_fsm_state5; reg [3:0] ap_NS_fsm;
initial begin
#0 ap_CS_fsm = 4'd1;
#0 ap_enable_reg_pp0_iter0 = 1'b0;
#0 ap_enable_reg_pp0_iter1 = 1'b0;
#0 ap_enable_reg_pp0_iter2 = 1'b0;
end
hls_mul_16s_16s_32_1_1 #(.ID(1),.NUM_STAGE(1),.din0_WIDTH(16),.din1_WIDTH(16),.dout_WIDTH(32)) mul_U1(.din0(a_q0),.din1(b_q0),.dout(m));
always @ (posedge clk) begin if (ap_rst == 1'b1) begin ap_CS_fsm <= ap_ST_fsm_state1; end else begin ap_CS_fsm <= ap_NS_fsm; end end
always @ (posedge clk) begin if (ap_rst == 1'b1) begin ap_enable_reg_pp0_iter0 <= 1'b0; end else begin if (((1'b0 == ap_block_pp0_stage0_subdone) & (1'b1 == ap_condition_pp0_exit_iter0_state2) & (1'b1 == ap_CS_fsm_pp0_stage0))) begin ap_enable_reg_pp0_iter0 <= 1'b0; end else if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin ap_enable_reg_pp0_iter0 <= 1'b1; end end end
always @ (posedge clk) begin if (ap_rst == 1'b1) begin ap_enable_reg_pp0_iter1 <= 1'b0; ap_enable_reg_pp0_iter2 <= 1'b0; end else begin if ((1'b0 == ap_block_pp0_stage0_subdone)) begin if ((1'b1 == ap_condition_pp0_exit_iter0_state2)) begin ap_enable_reg_pp0_iter1 <= (1'b1 ^ ap_condition_pp0_exit_iter0_state2); end else if ((1'b1 == 1'b1)) begin ap_enable_reg_pp0_iter1 <= ap_enable_reg_pp0_iter0; end ap_enable_reg_pp0_iter2 <= ap_enable_reg_pp0_iter1; end end end
always @ (posedge clk) begin if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin i_reg_80 <= 5'd0; acc_reg_91 <= 32'd0; end else begin if (((icmp_ln10_fu_102_p2 == 1'd0) & (ap_enable_reg_pp0_iter0 == 1'b1) & (1'b1 == ap_CS_fsm_pp0_stage0))) i_reg_80 <= i_1_fu_108_p2; if ((ap_enable_reg_pp0_iter2 == 1'b1) & (icmp1 == 1'd0)) acc_reg_91 <= $signed(acc_reg_91) + $signed(mul_reg); end end
always @ (posedge clk) begin icmp_ln10_reg_139 <= icmp_ln10_fu_102_p2; icmp1 <= icmp_ln10_reg_139; mul_reg <= m; end
always @ (*) begin if ((icmp_ln10_fu_102_p2 == 1'd1)) begin ap_condition_pp0_exit_iter0_state2 = 1'b1; end else begin ap_condition_pp0_exit_iter0_state2 = 1'b0; end end
always @ (*) begin if ((1'b1 == ap_CS_fsm_state5)) ap_done = 1'b1; else ap_done = 1'b0; end always @ (*) begin if (((ap_start == 1'b0) & (1'b1 == ap_CS_fsm_state1))) ap_idle = 1'b1; else ap_idle = 1'b0; end always @ (*) begin ap_ready = ap_done; a_ce0 = ap_enable_reg_pp0_iter0 & ap_CS_fsm_pp0_stage0; end
always @ (*) begin case (ap_CS_fsm) ap_ST_fsm_state1 : begin if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin ap_NS_fsm = ap_ST_fsm_pp0_stage0; end else begin ap_NS_fsm = ap_ST_fsm_state1; end end
 ap_ST_fsm_pp0_stage0 : begin if (~((1'b0 == ap_block_pp0_stage0_subdone) & (icmp_ln10_fu_102_p2 == 1'd1) & (ap_enable_reg_pp0_iter0 == 1'b1)) & ~((ap_enable_reg_pp0_iter2 == 1'b1) & (ap_enable_reg_pp0_iter1 == 1'b0))) ap_NS_fsm = ap_ST_fsm_pp0_stage0; else if (((ap_enable_reg_pp0_iter2 == 1'b1) & (ap_enable_reg_pp0_iter1 == 1'b0))) ap_NS_fsm = ap_ST_fsm_state5; else ap_NS_fsm = ap_ST_fsm_state5; end
 ap_ST_fsm_state5 : ap_NS_fsm = ap_ST_fsm_state1; default : ap_NS_fsm = 'bx; endcase end
assign a_address0 = i_reg_80[3:0]; assign ap_CS_fsm_pp0_stage0 = ap_CS_fsm[32'd1]; assign ap_CS_fsm_state1 = ap_CS_fsm[32'd0]; assign ap_CS_fsm_state5 = ap_CS_fsm[32'd3]; assign ap_block_pp0_stage0_subdone = ~(1'b1 == 1'b1); assign ap_return = acc_reg_91; assign i_1_fu_108_p2 = (i_reg_80 + 5'd1); assign icmp_ln10_fu_102_p2 = ((i_reg_80 == 5'd16) ? 1'b1 : 1'b0);
endmodule
