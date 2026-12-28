module lm1(input clk, input en, input logic [7:0] e = 8'd147, output logic [7:0] q); always_ff @(negedge clk) if (e[0]) q <= q + 1; endmodule
interface iv2; logic [7:0] s; endinterface
module lm5(input clk, input en, input logic [7:0] e = 8'd26, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k; endmodule
module wm6(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] x = 8'd55; lm5 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module lm8(input clk, input en, input logic [7:0] e = 8'd136, output logic [7:0] q); logic [7:0] k; initial k = 8'd61; always_latch if (en) k = e; assign q = k; endmodule
module lm11(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k; endmodule
module wm12(input clk, input en, input logic [7:0] e = 8'd190, output logic [7:0] q); lm11 u(.clk, .en, .e(e), .q(q)); endmodule
module lm15(input clk, input en, input logic [7:0] e = 8'd183, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k; endmodule
module wm16(input clk, input en, input logic [7:0] e, output logic [7:0] q = 8'd29); lm15 u(.clk, .en, .e(e), .q(q)); endmodule
module wm17(input clk, input en, input logic [7:0] e = 8'd234, output logic [7:0] q); logic [7:0] x = 8'd170; wm16 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module t(input clk, input en, input logic [7:0] a, output [103:0] o); iv2 v2(); lm1 uv2(.clk, .en, .e(a), .q(v2.s));
logic [7:0] x3 = v2.s; always_ff @(posedge clk) x3 <= x3 + a;
logic [7:0] x4; always_ff @(posedge v2.s[0]) x4 <= x4 + 1;
logic [15:0] v7 = 16'd50039; wm6 uv7(.clk, .en, .e(a), .q(v7[7:0])); wm6 wv7(.clk, .en, .e(a), .q(v7[8 +: 8]));
logic [7:0] v9 = 8'd175; lm8 uv9(.clk, .en, .e(v7[15:8]), .q(v9));
logic [7:0] x10 = x3; always_ff @(posedge clk) x10 <= x10 + a;
logic [7:0] v13 [2] = '{8'd166, 8'd7}; wm12 uv13(.clk, .en, .e(x10), .q(v13[0])); wm12 wv13(.clk, .en, .e(x3), .q(v13[1]));
logic [7:0] x14 = v7[15:8]; always_ff @(posedge clk) x14 <= x14 + a;
logic [7:0] v18 [2]; wm17 uv18(.clk, .en, .e(v13[1]), .q(v18[0])); wm17 wv18(.clk, .en, .e(x3), .q(v18[1]));
logic [7:0] x19; wire tx19 = v18[1] == 1; always_ff @(negedge tx19) x19 <= x19 + 1;
assign o = {v2.s, x3, x4, v7[7:0], v7[15:8], v9, x10, v13[0], v13[1], x14, v18[0], v18[1], x19}; endmodule
