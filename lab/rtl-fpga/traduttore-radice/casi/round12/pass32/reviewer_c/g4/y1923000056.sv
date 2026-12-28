module lm1(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] k = 2'd0; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module wm2(input clk, input en, input logic [1:0] e, output logic [1:0] q); lm1 u(.clk, .en, .e(e), .q(q)); endmodule
module lm5(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] k; initial k = 2'd2; always_latch if (en) k = e; assign q = k; endmodule
module wm6(input clk, input en, input logic [1:0] e = 2'd3, output logic [1:0] q = 2'd0); lm5 u(.clk, .en, .e(e), .q(q)); endmodule
module lm10(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] k = 2'd1; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module wm11(input clk, input en, input logic [1:0] e = 2'd2, output logic [1:0] q = 2'd0); lm10 u(.clk, .en, .e(e), .q(q)); endmodule
module wm12(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] x; wm11 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
interface iv13; logic [1:0] s; endinterface
module t(input clk, input en, input logic [1:0] a, output [15:0] o); logic [1:0] v3 [2]; wm2 uv3(.clk, .en, .e(a), .q(v3[0])); wm2 wv3(.clk, .en, .e(a), .q(v3[1]));
logic [1:0] x4; wire tx4 = v3[1] == 1; always_ff @(posedge tx4) x4 <= x4 + 1;
logic [3:0] v7 = 4'd2; wm6 uv7(.clk, .en, .e(v3[0]), .q(v7[1:0])); wm6 wv7(.clk, .en, .e(v3[0]), .q(v7[2 +: 2]));
logic [1:0] x8 = v7[1:0]; always_ff @(posedge clk) x8 <= x8 + a;
logic [1:0] x9; always_ff @(posedge v7[1:0]) x9 <= x9 + 1;
iv13 v13(); wm12 uv13(.clk, .en, .e(x8), .q(v13.s));
assign o = {v3[0], v3[1], x4, v7[1:0], v7[3:2], x8, x9, v13.s}; endmodule
