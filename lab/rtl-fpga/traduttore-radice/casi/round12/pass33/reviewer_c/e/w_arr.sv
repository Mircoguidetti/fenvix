module s(input clk, input [3:0] e [0:1] = '{4'd9, 4'd8}, output [3:0] z, output logic [3:0] n); assign z = e[1]; always_ff @(posedge clk) n <= n + e[1]; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic [3:0] w [0:1] = '{4'd5, 4'd6}; s u(.clk, .e(w), .z(o), .n); endmodule
