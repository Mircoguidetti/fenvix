module s(input clk, input [3:0] e = 4'd9, output [3:0] z, output logic [3:0] n); assign z = e; always_ff @(posedge clk) n <= n + e; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); for (genvar i = 0; i < 2; i++) begin : g logic [3:0] w = 4'd5 + 4'(i); wire [3:0] z, m; s u(.clk, .e(w), .z, .n(m)); end assign o = g[1].z; assign n = g[0].m; endmodule
