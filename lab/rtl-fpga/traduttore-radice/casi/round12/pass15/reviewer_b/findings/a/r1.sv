module sr #(parameter W=8)(input clk, input d, output logic [W-1:0] q); always_ff @(posedge clk) for (int i=0;i<W;i++) q[i] <= i==0 ? d : q[i-1]; endmodule
module t_d1(input clk, rst, req, ack, output logic s); always_ff @(posedge clk) s <= req & ~ack & ~rst; ap: assert property (@(posedge clk) disable iff (rst) $rose(req) |-> ##1 !s); endmodule
module t_d2(input clk, input ck2, req, output logic s, r); always_ff @(posedge clk) s <= req; always_ff @(posedge ck2) r <= s; cv: cover property (@(posedge clk) req ##1 req); endmodule
module t_d3(input clk, input [7:0] a, output logic [3:0] n); always_comb begin n = 0; while (n < 8 && !a[n[2:0]]) n++; end endmodule
module t_d4(input clk, input [7:0] a, output logic [3:0] n); always_comb begin int i; for (i = 0; i < 8; i++) if (a[i]) break; n = i; end endmodule
module t_d5(input clk, input [7:0] a, output logic [3:0] n); always_comb begin logic f; f = 0; n = 0; for (int i = 0; i < 8 && !f; i++) if (a[i]) f = 1; else n++; end endmodule
module t_d6(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] n1, n2; assign #1 n1 = ~a; always @(posedge clk) y <= #1 n1; endmodule
module t_d7(input clk, input a, b, output y, output logic q); wire w; assign w = a; assign w = b; assign y = w; always_ff @(posedge clk) q <= w; endmodule
module t_d8(input clk, input a, b, output y); buf (y, a); buf (y, b); endmodule
