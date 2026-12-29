module s(input clk, input [3:0] e = 4'd9, output [3:0] z, output logic [3:0] n, output logic [3:0] g); assign z = e; always_ff @(posedge clk) n <= n + e; always @(e) g = g + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n, g); struct packed { logic [3:0] a; } k; always_ff @(posedge clk) k <= d; s u(.clk, .e(k.a), .z(o), .n, .g); endmodule
