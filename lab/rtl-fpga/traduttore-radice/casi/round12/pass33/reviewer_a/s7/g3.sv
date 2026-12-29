typedef struct packed {logic [3:0] a; logic v;} st; module s(input clk, input [3:0] d, output st q); always_ff @(posedge clk) q <= '{d, ^d}; endmodule
module t(input clk, input [3:0] a, input i, output st y); st w[2]; s u(clk, a, w[0]); s v(clk, ~a, w[1]); assign y = w[i]; endmodule
