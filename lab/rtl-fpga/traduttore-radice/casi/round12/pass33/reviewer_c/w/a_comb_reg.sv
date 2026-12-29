module s(input clk, input [3:0] e = 4'd9, output [3:0] z, output logic [3:0] n, output logic [3:0] g); assign z = e; always_ff @(posedge clk) n <= n + e; always @(e) g = g + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n, g); logic [3:0] k; always_ff @(posedge clk) k <= d; logic [3:0] w; always_comb w = k; s u(.clk, .e(w), .z(o), .n, .g); endmodule
