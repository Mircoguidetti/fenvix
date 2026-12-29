module s(input clk, input [3:0] e = 4'd2, output [3:0] z, output logic [3:0] n); assign z = e; always @(e) n = n + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic [3:0] k; always_ff @(posedge clk) k <= d; s u(.clk, .e(k & d), .z(o), .n); endmodule
