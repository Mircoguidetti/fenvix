module lm1(input clk, input en, input logic [3:0] e = 4'd2, output logic [3:0] q); assign q = ~e; endmodule
module lm3(input clk, input en, input logic [3:0] e = 4'd1, output logic [3:0] q); always_ff @(negedge clk) if (e[0]) q <= q + 1; endmodule
module t(input clk, input en, input logic [3:0] a, output [19:0] o); logic [3:0] v2 [2]; lm1 uv2(.clk, .en, .e(a), .q(v2[0])); lm1 wv2(.clk, .en, .e(a), .q(v2[1]));
logic [1:0][3:0] v4 = {4'd7, 4'd13}; lm3 uv4[1:0](.clk, .en, .e({v2[1], a}), .q(v4));
logic [3:0] x5 = v2[1]; always_ff @(posedge clk) x5 <= x5 + a;
assign o = {v2[0], v2[1], v4[0], v4[1], x5}; endmodule
