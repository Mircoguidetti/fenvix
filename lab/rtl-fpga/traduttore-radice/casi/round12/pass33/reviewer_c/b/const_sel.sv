module s(input clk, input [3:0] e = 4'd9, output [3:0] z, output logic [3:0] n); assign z = e; always_ff @(posedge clk) n <= n + e; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n);logic [7:0] kk = 8'h35; wire [3:0] k = kk[3:0]; s u(.clk, .e(k), .z(o), .n); endmodule
