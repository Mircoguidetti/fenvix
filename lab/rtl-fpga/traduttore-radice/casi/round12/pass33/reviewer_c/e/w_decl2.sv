module s(input clk, input [3:0] e = 4'd9, output [3:0] z, output logic [3:0] n); assign z = e; always_ff @(posedge clk) n <= n + e; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic [3:0] w = 4'd5; s u[1:0](.clk, .e(w), .z(), .n()); assign o = w; always_ff @(posedge clk) n <= n + w; endmodule
