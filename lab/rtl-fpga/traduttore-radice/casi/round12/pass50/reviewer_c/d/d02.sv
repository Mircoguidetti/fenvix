// as an HLS tool writes it: one-hot FSM with x defaults, pipeline with ap_enable regs, #0 in initial, DSP module, sparsemux, blocking/combinational mix
`timescale 1 ns / 1 ps
(* use_dsp = "yes" *) module mac_muladd_16s_16s_32s_33_4_1_DSP48_0(input clk, input rst, input ce, input signed [16-1:0] in0, input signed [16-1:0] in1, input signed [32-1:0] in2, output signed [33-1:0] dout);
wire signed [27-1:0] a; wire signed [18-1:0] b; wire signed [48-1:0] c; wire signed [45-1:0] m; wire signed [48-1:0] p; reg signed [45-1:0] m_reg; reg signed [27-1:0] a_reg; reg signed [18-1:0] b_reg; reg signed [48-1:0] p_reg;
assign a = $signed(in0); assign b = $signed(in1); assign c = $signed(in2); assign m = a_reg * b_reg; assign p = m_reg + c;
always @(posedge clk) begin if (ce) begin m_reg <= m; a_reg <= a; b_reg <= b; p_reg <= p; end end
assign dout = p_reg;
endmodule
module buf_RAM_AUTO_1R1W #(parameter DataWidth = 16, AddressWidth = 5, AddressRange = 32)(address0, ce0, q0, address1, ce1, we1, d1, reset, clk);
input[AddressWidth-1:0] address0; input ce0; output reg[DataWidth-1:0] q0; input[AddressWidth-1:0] address1; input ce1; input we1; input[DataWidth-1:0] d1; input reset; input clk;
(* ram_style = "auto" *)reg [DataWidth-1:0] ram[0:AddressRange-1];
always @(posedge clk) begin if (ce0) begin q0 <= ram[address0]; end end
always @(posedge clk) begin if (ce1) begin if (we1) ram[address1] <= d1; end end
endmodule
module d02 (ap_clk, ap_rst, ap_start, ap_done, ap_idle, ap_ready, n, a_dout, a_empty_n, a_read, b_din, b_full_n, b_write, ap_return);
parameter ap_ST_fsm_state1 = 4'd1; parameter ap_ST_fsm_pp0_stage0 = 4'd2; parameter ap_ST_fsm_state8 = 4'd4; parameter ap_ST_fsm_state9 = 4'd8;
input ap_clk; input ap_rst; input ap_start; output ap_done; output ap_idle; output ap_ready; input [31:0] n; input [15:0] a_dout; input a_empty_n; output a_read; output [15:0] b_din; input b_full_n; output b_write; output [31:0] ap_return;
reg ap_done; reg ap_idle; reg ap_ready; reg a_read; reg b_write; reg ap_rst_n_inv;
(* fsm_encoding = "none" *) reg [3:0] ap_CS_fsm; wire ap_CS_fsm_state1; wire ap_CS_fsm_pp0_stage0; wire ap_CS_fsm_state8; wire ap_CS_fsm_state9;
reg [5:0] i_reg_100; reg [5:0] i_reg_100_pp0_iter1_reg; reg [31:0] sum; wire [0:0] icmp_ln10_fu_150_p2; reg [0:0] icmp_ln10_reg; reg [0:0] icmp_ln10_reg_pp0_iter1_reg; reg [0:0] icmp_ln10_reg_pp0_iter2_reg; reg ap_enable_reg_pp0_iter0; reg ap_enable_reg_pp0_iter1; reg ap_enable_reg_pp0_iter2; reg ap_enable_reg_pp0_iter3; reg ap_block_pp0_stage0_11001; reg ap_block_pp0_stage0_subdone; reg ap_condition_pp0_exit_iter0_state2; reg [3:0] ap_NS_fsm; reg signed [15:0] a_reg;
wire signed [32:0] grp_fu_dout; reg buf_ce0, buf_ce1, buf_we1; wire [15:0] buf_q0; reg grp_ce;
initial begin
#0 ap_CS_fsm = 4'd1;
#0 ap_enable_reg_pp0_iter0 = 1'b0;
#0 ap_enable_reg_pp0_iter1 = 1'b0;
#0 ap_enable_reg_pp0_iter2 = 1'b0;
#0 ap_enable_reg_pp0_iter3 = 1'b0;
end
buf_RAM_AUTO_1R1W #(.DataWidth(16), .AddressWidth(5), .AddressRange(32)) buf_U(.clk(ap_clk), .reset(ap_rst), .address0(i_reg_100[4:0]), .ce0(buf_ce0), .q0(buf_q0), .address1(i_reg_100_pp0_iter1_reg[4:0]), .ce1(buf_ce1), .we1(buf_we1), .d1(a_reg));
mac_muladd_16s_16s_32s_33_4_1_DSP48_0 mac(.clk(ap_clk), .rst(ap_rst), .ce(grp_ce), .in0(a_reg), .in1(buf_q0), .in2(sum), .dout(grp_fu_dout));
always @ (posedge ap_clk) begin if (ap_rst == 1'b1) begin ap_CS_fsm <= ap_ST_fsm_state1; end else begin ap_CS_fsm <= ap_NS_fsm; end end
always @ (posedge ap_clk) begin
    if (ap_rst == 1'b1) begin ap_enable_reg_pp0_iter0 <= 1'b0; end else begin
        if (((1'b1 == ap_condition_pp0_exit_iter0_state2) & (1'b1 == ap_CS_fsm_pp0_stage0) & (1'b0 == ap_block_pp0_stage0_subdone))) begin ap_enable_reg_pp0_iter0 <= 1'b0; end else if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin ap_enable_reg_pp0_iter0 <= 1'b1; end end end
always @ (posedge ap_clk) begin if (ap_rst == 1'b1) begin ap_enable_reg_pp0_iter1 <= 1'b0; end else begin if ((1'b0 == ap_block_pp0_stage0_subdone)) begin if ((1'b1 == ap_condition_pp0_exit_iter0_state2)) begin ap_enable_reg_pp0_iter1 <= (1'b1 ^ ap_condition_pp0_exit_iter0_state2); end else if ((1'b1 == 1'b1)) begin ap_enable_reg_pp0_iter1 <= ap_enable_reg_pp0_iter0; end end end end
always @ (posedge ap_clk) begin if (ap_rst == 1'b1) begin ap_enable_reg_pp0_iter2 <= 1'b0; ap_enable_reg_pp0_iter3 <= 1'b0; end else begin if ((1'b0 == ap_block_pp0_stage0_subdone)) begin ap_enable_reg_pp0_iter2 <= ap_enable_reg_pp0_iter1; ap_enable_reg_pp0_iter3 <= ap_enable_reg_pp0_iter2; end else if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin ap_enable_reg_pp0_iter3 <= 1'b0; end end end
always @ (posedge ap_clk) begin if (((1'b0 == ap_block_pp0_stage0_11001) & (ap_enable_reg_pp0_iter0 == 1'b1) & (1'b1 == ap_CS_fsm_pp0_stage0) & (icmp_ln10_fu_150_p2 == 1'd0))) begin i_reg_100 <= i_reg_100 + 6'd1; end else if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin i_reg_100 <= 6'd0; end end
always @ (posedge ap_clk) begin if (((1'b0 == ap_block_pp0_stage0_11001) & (icmp_ln10_reg_pp0_iter2_reg == 1'd0) & (ap_enable_reg_pp0_iter3 == 1'b1))) begin sum <= grp_fu_dout[31:0]; end else if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin sum <= 32'd0; end end
always @ (posedge ap_clk) begin if (((1'b0 == ap_block_pp0_stage0_11001) & (1'b1 == ap_CS_fsm_pp0_stage0))) begin i_reg_100_pp0_iter1_reg <= i_reg_100; icmp_ln10_reg <= icmp_ln10_fu_150_p2; icmp_ln10_reg_pp0_iter1_reg <= icmp_ln10_reg; end end
always @ (posedge ap_clk) begin if ((1'b0 == ap_block_pp0_stage0_11001)) begin icmp_ln10_reg_pp0_iter2_reg <= icmp_ln10_reg_pp0_iter1_reg; if (icmp_ln10_fu_150_p2 == 1'd0) a_reg <= a_dout; end end
always @ (*) begin if ((icmp_ln10_fu_150_p2 == 1'd1)) begin ap_condition_pp0_exit_iter0_state2 = 1'b1; end else begin ap_condition_pp0_exit_iter0_state2 = 1'b0; end end
always @ (*) begin if ((1'b1 == ap_CS_fsm_state9)) begin ap_done = 1'b1; end else begin ap_done = 1'b0; end end
always @ (*) begin if (((ap_start == 1'b0) & (1'b1 == ap_CS_fsm_state1))) begin ap_idle = 1'b1; end else begin ap_idle = 1'b0; end end
always @ (*) begin if ((1'b1 == ap_CS_fsm_state9)) begin ap_ready = 1'b1; end else begin ap_ready = 1'b0; end end
always @ (*) begin if (((1'b0 == ap_block_pp0_stage0_11001) & (ap_enable_reg_pp0_iter0 == 1'b1) & (1'b1 == ap_CS_fsm_pp0_stage0) & (icmp_ln10_fu_150_p2 == 1'd0))) begin a_read = 1'b1; end else begin a_read = 1'b0; end end
always @ (*) begin if (((1'b0 == ap_block_pp0_stage0_11001) & (ap_enable_reg_pp0_iter1 == 1'b1) & (1'b1 == ap_CS_fsm_pp0_stage0) & (icmp_ln10_reg == 1'd0))) begin b_write = 1'b1; buf_ce1 = 1'b1; buf_we1 = 1'b1; end else begin b_write = 1'b0; buf_ce1 = 1'b0; buf_we1 = 1'b0; end end
always @ (*) begin buf_ce0 = 1'b0; grp_ce = 1'b0; if ((1'b0 == ap_block_pp0_stage0_11001)) begin buf_ce0 = 1'b1; grp_ce = 1'b1; end end
always @ (*) begin ap_block_pp0_stage0_11001 = (((icmp_ln10_reg == 1'd0) & (b_full_n == 1'b0) & (ap_enable_reg_pp0_iter1 == 1'b1)) | ((icmp_ln10_fu_150_p2 == 1'd0) & (a_empty_n == 1'b0) & (ap_enable_reg_pp0_iter0 == 1'b1))); ap_block_pp0_stage0_subdone = ap_block_pp0_stage0_11001; end
always @ (*) begin
    case (ap_CS_fsm)
        ap_ST_fsm_state1 : begin if (((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1))) begin ap_NS_fsm = ap_ST_fsm_pp0_stage0; end else begin ap_NS_fsm = ap_ST_fsm_state1; end end
        ap_ST_fsm_pp0_stage0 : begin if ((~((1'b0 == ap_block_pp0_stage0_subdone) & (ap_enable_reg_pp0_iter0 == 1'b1) & (icmp_ln10_fu_150_p2 == 1'd1) & (ap_enable_reg_pp0_iter1 == 1'b0)) & ~((1'b0 == ap_block_pp0_stage0_subdone) & (ap_enable_reg_pp0_iter3 == 1'b1) & (ap_enable_reg_pp0_iter2 == 1'b0)))) begin ap_NS_fsm = ap_ST_fsm_pp0_stage0; end else begin ap_NS_fsm = ap_ST_fsm_state8; end end
        ap_ST_fsm_state8 : begin ap_NS_fsm = ap_ST_fsm_state9; end
        ap_ST_fsm_state9 : begin ap_NS_fsm = ap_ST_fsm_state1; end
        default : begin ap_NS_fsm = 'bx; end
    endcase end
assign ap_CS_fsm_pp0_stage0 = ap_CS_fsm[32'd1]; assign ap_CS_fsm_state1 = ap_CS_fsm[32'd0]; assign ap_CS_fsm_state8 = ap_CS_fsm[32'd2]; assign ap_CS_fsm_state9 = ap_CS_fsm[32'd3];
assign icmp_ln10_fu_150_p2 = ((i_reg_100 == 6'd32) || ($signed({26'd0, i_reg_100}) >= $signed(n)) ? 1'b1 : 1'b0); assign b_din = (a_reg ^ {{8{a_reg[15]}}, {a_reg[15:8]}}); assign ap_return = sum;
always @(*) ap_rst_n_inv = ~ap_rst;
endmodule
