module lm1(input clk, input en, input logic [3:0] e = 4'd2, output logic [3:0] q); always_latch if (en) q = e; endmodule
module lm4(input clk, input en, input logic [3:0] e, output logic [3:0] q); assign q = ~e; endmodule
module t(input clk, input en, input logic [3:0] a, output [23:0] o); logic [1:0][3:0] v2 = {4'd2, 4'd0}; lm1 uv2[1:0](.clk, .en, .e({a, a}), .q(v2));
logic [3:0] x3 = v2[0]; always_ff @(posedge clk) x3 <= x3 + a;
struct packed {logic [3:0] x, y;} v5; lm4 uv5(.clk, .en, .e(a), .q(v5.x)); lm4 wv5(.clk, .en, .e(v2[0]), .q(v5.y));
logic [3:0] x6 = v5.y; always_ff @(posedge clk) x6 <= x6 + a;
assign o = {v2[0], v2[1], x3, v5.x, v5.y, x6}; endmodule
