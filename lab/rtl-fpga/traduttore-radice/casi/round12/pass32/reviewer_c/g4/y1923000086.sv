module lm1(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] k = 2'd0; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module wm2(input clk, input en, input logic [1:0] e, output logic [1:0] q = 2'd3); lm1 u(.clk, .en, .e(e), .q(q)); endmodule
interface iv3; logic [1:0] s; endinterface
module lm5(input clk, input en, input logic [1:0] e, output logic [1:0] q); always_ff @(posedge clk) q <= e; endmodule
interface iv6; logic [1:0] s; endinterface
module lm8(input clk, input en, input logic [1:0] e = 2'd3, output logic [1:0] q); assign q = ~e; endmodule
module wm9(input clk, input en, input logic [1:0] e, output logic [1:0] q); lm8 u(.clk, .en, .e(e), .q(q)); endmodule
module lm12(input clk, input en, input logic [1:0] e, output logic [1:0] q = 2'd1); always_latch if (en) q = e; endmodule
module t(input clk, input en, input logic [1:0] a, output [19:0] o); iv3 v3(); wm2 uv3(.clk, .en, .e(a), .q(v3.s));
logic [1:0] x4; always_ff @(posedge v3.s[0]) x4 <= x4 + 1;
iv6 v6(); lm5 uv6(.clk, .en, .e(v3.s), .q(v6.s));
logic [1:0] x7; always_ff @(negedge v6.s[0]) x7 <= x7 + 1;
logic [1:0] v10; wm9 uv10(.clk, .en, .e(v6.s), .q(v10));
logic [1:0] x11; always_ff @(posedge v10[0]) x11 <= x11 + 1;
logic [3:0] v13; lm12 uv13(.clk, .en, .e(x7), .q(v13[1:0])); lm12 wv13(.clk, .en, .e(v10), .q(v13[2 +: 2]));
logic [1:0] x14 = x7; always_ff @(posedge clk) x14 <= x14 + a;
logic [1:0] x15; always_ff @(posedge v13[1:0]) x15 <= x15 + 1;
assign o = {v3.s, x4, v6.s, x7, v10, x11, v13[1:0], v13[3:2], x14, x15}; endmodule
