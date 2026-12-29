typedef enum logic [3:0] { A = 5, B = 9 } en;
module s(input clk, input en e = B, output [3:0] z, output logic [3:0] n); assign z = e; always_ff @(posedge clk) n <= n + e; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); en w = A; s u(.clk, .e(w), .z(o), .n); endmodule
