module t_w1(input clk, input [3:0] a, output logic [3:0] y1, e1); always begin @(posedge clk); y1 <= a; end always_ff @(posedge clk) e1 <= a; endmodule
module t_w2(input clk, input [3:0] a, output logic [3:0] y1, e1); always begin wait (clk); y1 = a; wait (!clk); end always_ff @(posedge clk) e1 <= a; endmodule
module t_w3(input clk, input [3:0] a, output logic [3:0] y1, e1); initial begin y1 = 0; @(posedge clk); y1 = 5; end always_ff @(posedge clk) e1 <= 5; endmodule
module t_w4(input clk, input [3:0] a, output logic [3:0] y1, e1); always @(posedge clk) begin y1 = a; @(negedge clk) y1 = ~a; end assign e1 = y1; endmodule
module t_w5(input clk, input [3:0] a, output logic [3:0] y1, e1); logic c = 0; always #5 c = ~c; always @(posedge c) y1 <= a; assign e1 = y1; endmodule
module t_w6(input clk, input [3:0] a, output logic [3:0] y1, e1); trireg [3:0] t; assign t = clk ? a : 'z; assign y1 = t; assign e1 = y1; endmodule
module t_w7(input clk, input [3:0] a, output logic [3:0] y1, e1); always @(posedge clk) begin #1; y1 <= a; end assign e1 = y1; endmodule
module t_w8(input clk, input [3:0] a, output logic [3:0] y1, e1); wire #3 t = a[0]; wire [3:0] #(1,2) u = a; assign #1 y1 = {u[3:1], t}; assign e1 = y1; endmodule
module t_w9(input clk, input [3:0] a, output wire [3:0] y1, e1); tran (y1[0], a[0]); assign y1[3:1] = a[3:1]; assign e1 = a; endmodule
module t_w10(input clk, input [3:0] a, output wire [3:0] y1, e1); nmos (y1[0], a[0], a[1]); pullup (y1[0]); assign y1[3:1] = a[3:1]; assign e1 = {a[3:1], a[1] ? a[0] : 1'b1}; endmodule
module t_w11(input clk, input [3:0] a, output wire [3:0] y1, e1); wire [3:0] t; alias t = y1; assign t = a; assign e1 = a; endmodule
module t_w12(input clk, input [3:0] a, output logic [3:0] y1, e1); always_ff @(posedge clk) y1 <= #1 a; always_ff @(negedge clk) e1 <= y1; endmodule
module t_w13(input clk, input [3:0] a, output logic [3:0] y1, e1); always_comb begin y1 = a; assert #0 (a != 3) else y1 = 0; end assign e1 = a; endmodule
module t_w14(input clk, input [3:0] a, output logic [3:0] y1, e1); checker ck(logic c, logic [3:0] d); logic [3:0] q; always_ff @(posedge c) q <= d; endchecker ck u(clk, a); assign y1 = u.q; always_ff @(posedge clk) e1 <= a; endmodule
module t_w15(input clk, input [3:0] a, output logic [3:0] y1, e1); program p(input c, input [3:0] d); endprogram assign y1 = a; assign e1 = a; endmodule
module t_w16(input clk, input [3:0] a, output logic [3:0] y1, e1); sequence s; a[0] ##1 a[1]; endsequence cover sequence (@(posedge clk) s) y1 <= y1 + 1; assign e1 = 0; endmodule
module t_w17(input clk, input [3:0] a, output logic [3:0] y1, e1); assign (pull0, strong1) y1[0] = a[0]; assign y1[3:1] = 0; assign e1 = a[0]; endmodule
module t_w18(input clk, input [3:0] a, output logic [3:0] y1, e1); logic [3:0] q [$]; always_ff @(posedge clk) begin q.push_back(a); if (q.size() > 2) y1 <= q.pop_front(); end assign e1 = y1; endmodule
