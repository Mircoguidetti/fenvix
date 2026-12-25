module t_c1(input clk, input a, b, output y); and #2 g(y, a, b); endmodule
module t_c2(input clk, input a, b, output y); wire #5 w = a & b; assign y = w; endmodule
module t_c3(input clk, input a, b, output y); wire #5 w; assign w = a & b; assign y = w; endmodule
module t_c4(input clk, input a, b, output reg y, output reg z); always @(posedge clk) begin y <= a; @(posedge clk); z <= b; end endmodule
module t_c5(input clk, input a, b, output reg y); always begin @(posedge clk); y <= a; end endmodule
module t_c6(input clk, input a, b, output reg y); always @(posedge clk) begin wait (b); y <= a; end endmodule
module t_c7(input clk, input a, b, output reg y); initial begin y = 0; @(posedge clk); y = 1; end endmodule
module t_c8(input clk, input a, b, output reg y); always @(posedge clk) begin #1; y <= a; end endmodule
module t_c9(input clk, input a, b, output reg y); always @(posedge clk) y <= repeat (2) @(posedge clk) a; endmodule
module t_ca(input clk, input a, b, output reg y); always @(posedge clk) begin y <= a; assert (a | b | 1); end p1: assert property (@(posedge clk) a |-> ##[0:2] 1); c1: cover property (@(posedge clk) a ##1 b); endmodule
module t_cb(input clk, input a, b, output reg y); always @(posedge clk) begin y = a; y <= #0 b; end endmodule
module t_cc(input clk, input a, b, output reg y); always @(posedge clk) fork y <= a; join endmodule
module t_cd(input clk, input a, b, output y); bufif1 #1 g(y, a, 1'b1); endmodule
module t_ce(input clk, input a, b, output y); not #(1,2) g(y, a); endmodule
module t_cf(input clk, input a, b, output y); assign (strong1, weak0) y = a; endmodule
module t_cg(input clk, input a, b, output y); tri1 w; assign w = b ? a : 1'bz; assign y = w; endmodule
module t_ch(input clk, input a, b, output y); trireg w; assign w = b ? a : 1'bz; assign y = w; endmodule
module t_ci(input clk, input a, b, output y); nmos n(y, a, b); endmodule
module t_cj(input clk, input a, b, output y); wire w; pulldown (w); bufif1 (w, a, b); assign y = w; endmodule
module t_ck(input clk, input a, b, output y); wire w; tran t(w, a); assign y = w; endmodule
module t_cl(input clk, input [3:0] a, b, output y); wire [3:0] w = 4'b1zz0; assign y = ^w | a[0]; endmodule
