typedef struct packed {logic [3:0] a, b;} st;
module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [7:0] y); st w = 8'h35; s u(clk, w.a); s v(clk, w.b); assign y = w; endmodule
