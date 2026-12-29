typedef enum logic [1:0] {A,B,C} e; module s(input clk, input r, output e q); always_ff @(posedge clk) if (r) q <= A; else q <= q == C ? A : e'(q+1); endmodule
module t(input clk, input r, output [1:0] y); e w = C; s u(clk, r, w); assign y = w; endmodule
