module s(input clk, input logic e = 1'b1, output [3:0] z, output logic [3:0] n); assign z = {3'd0, e}; always_ff @(posedge clk) n <= n + {3'd0, e}; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic w = 1'b0; s u(.clk, .e(w), .z(o), .n); endmodule
