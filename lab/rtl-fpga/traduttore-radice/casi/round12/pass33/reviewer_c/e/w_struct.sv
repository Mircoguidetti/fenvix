typedef struct packed { logic [1:0] a, b; } st;
module s(input clk, input st e = 4'd9, output [3:0] z, output logic [3:0] n); assign z = {e.b, e.a}; always_ff @(posedge clk) n <= n + {e.b, e.a}; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); st w = '{1, 2}; s u(.clk, .e(w), .z(o), .n); endmodule
