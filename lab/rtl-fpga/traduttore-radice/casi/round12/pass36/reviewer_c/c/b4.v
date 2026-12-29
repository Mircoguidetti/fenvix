`timescale 1 ns / 1 ps
(* CORE_GENERATION_INFO="conv,hls_ip" *)
module b4 (ap_clk, ap_rst, ap_start, ap_done, ap_idle, ap_ready, a_address0, a_ce0, a_q0, b_address0, b_ce0, b_q0, res_V_din, res_V_full_n, res_V_write, ap_return);
parameter    ap_ST_fsm_state1 = 5'd1;
parameter    ap_ST_fsm_pp0_stage0 = 5'd2;
parameter    ap_ST_fsm_state6 = 5'd4;
parameter    ap_ST_fsm_state7 = 5'd8;
parameter    ap_ST_fsm_state8 = 5'd16;
input   ap_clk; input   ap_rst; input   ap_start; output   ap_done; output   ap_idle; output   ap_ready;
output  [4:0] a_address0; output   a_ce0; input  signed [15:0] a_q0; output  [4:0] b_address0; output   b_ce0; input signed [15:0] b_q0;
output  [31:0] res_V_din; input res_V_full_n; output res_V_write; output [31:0] ap_return;
reg ap_done; reg ap_idle; reg ap_ready; reg a_ce0; reg b_ce0; reg res_V_write;
(* fsm_encoding = "none" *) reg   [4:0] ap_CS_fsm;
wire    ap_CS_fsm_state1;
reg   [5:0] i_reg_100; wire   [0:0] icmp_ln8_fu_116_p2; reg   [0:0] icmp_ln8_reg_150; reg [0:0] icmp_ln8_reg_150_pp0_iter1_reg;
wire    ap_CS_fsm_pp0_stage0; wire    ap_block_state2_pp0_stage0_iter0; wire ap_block_pp0_stage0_11001;
wire   [5:0] add_ln8_fu_122_p2; reg ap_enable_reg_pp0_iter0; reg ap_enable_reg_pp0_iter1; reg ap_enable_reg_pp0_iter2;
reg signed [31:0] sum_reg_88; wire signed [31:0] mul_ln9_fu; reg signed [31:0] mul_ln9_reg; wire [31:0] sum_fu;
reg ap_condition_pp0_exit_iter0_state2; wire ap_CS_fsm_state6; wire ap_CS_fsm_state7; reg ap_block_state7; reg [4:0] ap_NS_fsm; wire ap_block_pp0_stage0_subdone; reg ap_idle_pp0; wire ap_enable_pp0;
wire ap_ce_reg;
initial begin
#0 ap_CS_fsm = 5'd1;
#0 ap_enable_reg_pp0_iter0 = 1'b0;
#0 ap_enable_reg_pp0_iter1 = 1'b0;
#0 ap_enable_reg_pp0_iter2 = 1'b0;
end
conv_mul_16s_16s_32_1_1 #(.ID( 1 ), .NUM_STAGE( 1 ), .din0_WIDTH( 16 ), .din1_WIDTH( 16 ), .dout_WIDTH( 32 )) U1(.din0(a_q0), .din1(b_q0), .dout(mul_ln9_fu));
always @ (posedge ap_clk) begin
    if (ap_rst == 1'b1) begin ap_CS_fsm <= ap_ST_fsm_state1; end else begin ap_CS_fsm <= ap_NS_fsm; end
end
always @ (posedge ap_clk) begin
    if (ap_rst == 1'b1) begin ap_enable_reg_pp0_iter0 <= 1'b0; end else begin
        if (((1'b0 == ap_block_pp0_stage0_subdone) & (1'b1 == ap_condition_pp0_exit_iter0_state2) & (1'b1 == ap_CS_fsm_pp0_stage0))) begin ap_enable_reg_pp0_iter0 <= 1'b0;
        end else if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin ap_enable_reg_pp0_iter0 <= 1'b1; end
    end
end
always @ (posedge ap_clk) begin
    if (ap_rst == 1'b1) begin ap_enable_reg_pp0_iter1 <= 1'b0; end else begin
        if ((1'b0 == ap_block_pp0_stage0_subdone)) begin
            if ((1'b1 == ap_condition_pp0_exit_iter0_state2)) begin ap_enable_reg_pp0_iter1 <= (1'b1 ^ ap_condition_pp0_exit_iter0_state2);
            end else if ((1'b1 == 1'b1)) begin ap_enable_reg_pp0_iter1 <= ap_enable_reg_pp0_iter0; end
        end
    end
end
always @ (posedge ap_clk) begin
    if (ap_rst == 1'b1) begin ap_enable_reg_pp0_iter2 <= 1'b0; end else begin
        if ((1'b0 == ap_block_pp0_stage0_subdone)) begin ap_enable_reg_pp0_iter2 <= ap_enable_reg_pp0_iter1;
        end else if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin ap_enable_reg_pp0_iter2 <= 1'b0; end
    end
end
always @ (posedge ap_clk) begin
    if (((icmp_ln8_fu_116_p2 == 1'd0) & (ap_enable_reg_pp0_iter0 == 1'b1) & (1'b1 == ap_CS_fsm_pp0_stage0) & (1'b0 == ap_block_pp0_stage0_11001))) begin i_reg_100 <= add_ln8_fu_122_p2;
    end else if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin i_reg_100 <= 6'd0; end
end
always @ (posedge ap_clk) begin
    if (((icmp_ln8_reg_150_pp0_iter1_reg == 1'd0) & (ap_enable_reg_pp0_iter2 == 1'b1) & (1'b0 == ap_block_pp0_stage0_11001))) begin sum_reg_88 <= sum_fu;
    end else if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin sum_reg_88 <= 32'd0; end
end
always @ (posedge ap_clk) begin
    if (((1'b1 == ap_CS_fsm_pp0_stage0) & (1'b0 == ap_block_pp0_stage0_11001))) begin icmp_ln8_reg_150 <= icmp_ln8_fu_116_p2; icmp_ln8_reg_150_pp0_iter1_reg <= icmp_ln8_reg_150; end
end
always @ (posedge ap_clk) begin
    if (((icmp_ln8_reg_150 == 1'd0) & (1'b0 == ap_block_pp0_stage0_11001))) begin mul_ln9_reg <= mul_ln9_fu; end
end
always @ (*) begin if (((ap_enable_reg_pp0_iter0 == 1'b1) & (1'b1 == ap_CS_fsm_pp0_stage0))) begin a_ce0 = 1'b1; end else begin a_ce0 = 1'b0; end end
always @ (*) begin if ((icmp_ln8_fu_116_p2 == 1'd1)) begin ap_condition_pp0_exit_iter0_state2 = 1'b1; end else begin ap_condition_pp0_exit_iter0_state2 = 1'b0; end end
always @ (*) begin if (((res_V_full_n == 1'b1) & (1'b1 == ap_CS_fsm_state7))) begin ap_done = 1'b1; end else begin ap_done = 1'b0; end end
always @ (*) begin if (((ap_start == 1'b0) & (1'b1 == ap_CS_fsm_state1))) begin ap_idle = 1'b1; end else begin ap_idle = 1'b0; end end
always @ (*) begin b_ce0 = a_ce0; ap_ready = ap_done; res_V_write = ap_done; end
always @ (*) begin
    case (ap_CS_fsm)
        ap_ST_fsm_state1 : begin if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin ap_NS_fsm = ap_ST_fsm_pp0_stage0; end else begin ap_NS_fsm = ap_ST_fsm_state1; end end
        ap_ST_fsm_pp0_stage0 : begin
            if ((~((icmp_ln8_fu_116_p2 == 1'd1) & (ap_enable_reg_pp0_iter0 == 1'b1) & (1'b0 == ap_block_pp0_stage0_subdone) & (ap_enable_reg_pp0_iter1 == 1'b0)) & ~((ap_enable_reg_pp0_iter2 == 1'b1) & (1'b0 == ap_block_pp0_stage0_subdone) & (ap_enable_reg_pp0_iter1 == 1'b0)))) begin
                ap_NS_fsm = ap_ST_fsm_pp0_stage0;
            end else begin ap_NS_fsm = ap_ST_fsm_state6; end
        end
        ap_ST_fsm_state6 : begin ap_NS_fsm = ap_ST_fsm_state7; end
        ap_ST_fsm_state7 : begin if (((res_V_full_n == 1'b1) & (1'b1 == ap_CS_fsm_state7))) begin ap_NS_fsm = ap_ST_fsm_state1; end else begin ap_NS_fsm = ap_ST_fsm_state7; end end
        default : begin ap_NS_fsm = 'bx; end
    endcase
end
assign a_address0 = i_reg_100; assign b_address0 = i_reg_100;
assign add_ln8_fu_122_p2 = (i_reg_100 + 6'd1);
assign ap_CS_fsm_pp0_stage0 = ap_CS_fsm[32'd1]; assign ap_CS_fsm_state1 = ap_CS_fsm[32'd0]; assign ap_CS_fsm_state6 = ap_CS_fsm[32'd2]; assign ap_CS_fsm_state7 = ap_CS_fsm[32'd3];
assign ap_block_pp0_stage0_11001 = ~(1'b1 == 1'b1); assign ap_block_pp0_stage0_subdone = ~(1'b1 == 1'b1);
assign icmp_ln8_fu_116_p2 = ((i_reg_100 == 6'd32) ? 1'b1 : 1'b0);
assign sum_fu = ($signed(mul_ln9_reg) + $signed(sum_reg_88));
assign res_V_din = $signed(sum_reg_88) / 32'sd7; assign ap_return = ($signed(sum_reg_88) % $signed({{16{1'b0}},{a_q0}}));
endmodule
module conv_mul_16s_16s_32_1_1(din0, din1, dout);
parameter ID = 1; parameter NUM_STAGE = 0; parameter din0_WIDTH = 14; parameter din1_WIDTH = 12; parameter dout_WIDTH = 26;
input [din0_WIDTH - 1 : 0] din0; input [din1_WIDTH - 1 : 0] din1; output [dout_WIDTH - 1 : 0] dout;
wire signed [dout_WIDTH - 1 : 0] tmp_product;
assign tmp_product = $signed(din0) * $signed(din1);
assign dout = tmp_product;
endmodule
