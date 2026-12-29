module c02(ap_clk, ap_rst_n, ap_start, ap_done, ap_idle, ap_ready, x_dout, x_empty_n, x_read, k, y_din, y_full_n, y_write);
parameter ap_ST_fsm_state1 = 4'd1; parameter ap_ST_fsm_pp0_stage0 = 4'd2; parameter ap_ST_fsm_state5 = 4'd4; parameter ap_ST_fsm_state6=4'd8;
input ap_clk, ap_rst_n, ap_start; output ap_done, ap_idle, ap_ready; input [17:0] x_dout; input x_empty_n; output x_read; input [9:0] k; output [31:0] y_din; input y_full_n; output y_write;
reg ap_done, ap_idle, ap_ready, x_read, y_write; reg ap_rst_n_inv;
(* fsm_encoding = "none" *) reg [3:0] ap_CS_fsm; reg [3:0] ap_NS_fsm; wire ap_CS_fsm_state1 = ap_CS_fsm[32'd0], pp0 = ap_CS_fsm[32'd1], st6 = ap_CS_fsm[32'd3];
reg [3:0] i_reg; reg signed [31:0] acc; reg signed [27:0] mul_reg; reg it1, it2; wire blk = (x_empty_n == 1'b0) && (icmp == 1'b0) && pp0; wire [0:0] icmp = (i_reg == 4'd9) ? 1'b1 : 1'b0;
wire signed [27:0] mul_ln; assign mul_ln = $signed(x_dout) * $signed({{1'b0},{k}});
initial begin #0 ap_CS_fsm = 4'd1; #0 it1 = 1'b0; #0 it2 = 1'b0; end
always @(*) ap_rst_n_inv = ~ap_rst_n;
always @(posedge ap_clk) begin if (ap_rst_n_inv == 1'b1) ap_CS_fsm <= ap_ST_fsm_state1; else ap_CS_fsm <= ap_NS_fsm; end
always @(posedge ap_clk) begin if (ap_rst_n_inv == 1'b1) it1 <= 1'b0; else if ((pp0 == 1'b1) & (blk==1'b0)) it1 <= ~icmp; end
always @(posedge ap_clk) begin if (ap_rst_n_inv == 1'b1) it2 <= 1'b0; else if (blk == 1'b0) it2 <= it1; end
always @(posedge ap_clk) begin if ((1'b1 == ap_CS_fsm_state1) & (ap_start == 1'b1)) begin i_reg <= 4'd0; acc <= 32'd0; end else begin if ((pp0==1'b1)&(blk==1'b0)&(icmp==1'd0)) i_reg <= i_reg + 4'd1; if ((it2 == 1'b1) & (blk==1'b0)) acc <= $signed(acc) + $signed({{4{mul_reg[27]}},mul_reg}); end end
always @(posedge ap_clk) if ((blk==1'b0)) mul_reg <= mul_ln;
always @(*) begin if ((pp0==1'b1)&(x_empty_n==1'b1)&(icmp==1'd0)) x_read = 1'b1; else x_read = 1'b0; end
always @(*) begin if ((1'b1==st6)&(y_full_n==1'b1)) begin y_write=1'b1; ap_done=1'b1; ap_ready=1'b1; end else begin y_write=0; ap_done=0; ap_ready=0; end if ((ap_start==1'b0)&(1'b1==ap_CS_fsm_state1)) ap_idle=1; else ap_idle=0; end
always @(*) begin case (ap_CS_fsm)
 ap_ST_fsm_state1: if (ap_start==1'b1) ap_NS_fsm = ap_ST_fsm_pp0_stage0; else ap_NS_fsm = ap_ST_fsm_state1;
 ap_ST_fsm_pp0_stage0: if (~((blk==1'b0)&(icmp==1'd1))) ap_NS_fsm = ap_ST_fsm_pp0_stage0; else ap_NS_fsm = ap_ST_fsm_state5;
 ap_ST_fsm_state5: if (it1|it2) ap_NS_fsm = ap_ST_fsm_state5; else ap_NS_fsm = ap_ST_fsm_state6;
 ap_ST_fsm_state6: if (y_full_n==1'b1) ap_NS_fsm = ap_ST_fsm_state1; else ap_NS_fsm = ap_ST_fsm_state6;
 default: ap_NS_fsm = 'bx; endcase end
assign y_din = $signed(acc) >>> 32'd3;
endmodule
