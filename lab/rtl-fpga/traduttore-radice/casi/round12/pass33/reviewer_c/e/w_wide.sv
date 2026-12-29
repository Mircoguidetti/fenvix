module s(input clk, input [99:0] e = {4'd9, 96'd3}, output [3:0] z, output logic [3:0] n); assign z = e[99:96]; always_ff @(posedge clk) n <= n + e[99:96]; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic [99:0] w = {4'd5, 96'd7}; s u(.clk, .e(w), .z(o), .n); endmodule
