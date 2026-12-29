module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [1:0] a = 2'd2, b = 2'd1; s u(clk, {a,b}); assign y = {b,a}; endmodule
