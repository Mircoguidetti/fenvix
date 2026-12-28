module lm1(input clk, input en, input logic [3:0] e = 4'd14, output logic [3:0] q); logic [3:0] k; initial k = 4'd5; always_latch if (en) k = e; assign q = k; endmodule
module wm2(input clk, input en, input logic [3:0] e = 4'd10, output logic [3:0] q = 4'd6); lm1 u(.clk, .en, .e(e), .q(q)); endmodule
module lm4(input clk, input en, input logic [3:0] e, output logic [3:0] q); logic [3:0] k = 4'd10; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module lm6(input clk, input en, input logic [3:0] e = 4'd0, output logic [3:0] q); logic [3:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k; endmodule
interface iv7; logic [3:0] s; endinterface
module lm10(input clk, input en, input logic [3:0] e, output logic [3:0] q); initial q = 4'd11; always_ff @(posedge clk) if (en) q <= e; endmodule
module lm12(input clk, input en, input logic [3:0] e, output logic [3:0] q); always_ff @(negedge clk) if (e[0]) q <= q + 1; endmodule
module t(input clk, input en, input logic [3:0] a, output [43:0] o); logic [7:0] v3 = 8'd195; wm2 uv3(.clk, .en, .e(a), .q(v3[3:0])); wm2 wv3(.clk, .en, .e(a), .q(v3[4 +: 4]));
struct packed {logic [3:0] x, y;} v5; lm4 uv5(.clk, .en, .e(a), .q(v5.x)); lm4 wv5(.clk, .en, .e(a), .q(v5.y));
iv7 v7(); lm6 uv7(.clk, .en, .e(v3[7:4]), .q(v7.s));
logic [3:0] x8 = v3[7:4]; always_ff @(posedge clk) x8 <= x8 + a;
logic [3:0] x9; always_ff @(negedge v3[7:4]) x9 <= x9 + 1;
logic [3:0] v11 = 4'd8; lm10 uv11(.clk, .en, .e(v7.s), .q(v11));
logic [3:0] v13 [2] = '{4'd0, 4'd5}; lm12 uv13(.clk, .en, .e(v3[3:0]), .q(v13[0])); lm12 wv13(.clk, .en, .e(v7.s), .q(v13[1]));
logic [3:0] x14; wire tx14 = v13[1] == 1; always_ff @(posedge tx14) x14 <= x14 + 1;
assign o = {v3[3:0], v3[7:4], v5.x, v5.y, v7.s, x8, x9, v11, v13[0], v13[1], x14}; endmodule
