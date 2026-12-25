module sub(input clk, input en, output reg q); initial q = 1; always @(posedge clk) if (en) q <= ~q; endmodule
module t_s6(input clk, input [3:0] a, output logic [3:0] y); wire q1, q2; sub s1(clk, a[0], q1); sub s2(q1, a[1], q2); always_ff @(posedge q2) y <= y + 1; endmodule
