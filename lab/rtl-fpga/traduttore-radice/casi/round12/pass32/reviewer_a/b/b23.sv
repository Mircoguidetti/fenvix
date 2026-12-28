// b23 same, struct
module s(input clk, input [3:0] a, output logic [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); typedef struct packed {logic [1:0] a, b;} st; st w = '{2'd1, 2'd2}; s u(clk, a, w); assign y = w; endmodule
