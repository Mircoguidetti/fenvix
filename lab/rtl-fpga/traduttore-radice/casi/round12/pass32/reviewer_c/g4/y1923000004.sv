module lm1(input clk, input en, input logic [3:0] e = 4'd6, output logic [3:0] q); assign q = ~e; endmodule
module lm3(input clk, input en, input logic [3:0] e = 4'd14, output logic [3:0] q = 4'd10); always_ff @(negedge clk) if (e[0]) q <= q + 1; endmodule
module wm4(input clk, input en, input logic [3:0] e, output logic [3:0] q); logic [3:0] x; lm3 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module wm5(input clk, input en, input logic [3:0] e = 4'd12, output logic [3:0] q); logic [3:0] x = 4'd12; wm4 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module lm8(input clk, input en, input logic [3:0] e = 4'd8, output logic [3:0] q); logic [3:0] k; initial k = 4'd1; always_latch if (en) k = e; assign q = k; endmodule
module lm12(input clk, input en, input logic [3:0] e, output logic [3:0] q); logic [3:0] k = 4'd10; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
interface iv13; logic [3:0] s; endinterface
module lm14(input clk, input en, input logic [3:0] e = 4'd1, output logic [3:0] q); always_ff @(negedge clk) if (e[0]) q <= q + 1; endmodule
module t(input clk, input en, input logic [3:0] a, output [47:0] o); logic [1:0][3:0] v2; for (genvar g = 0; g < 2; g++) begin : Gv2 logic [3:0] z = 4'(g + 0); lm1 u(.clk, .en, .e(a), .q(z)); assign v2[g] = z; end
logic [3:0] v6; wm5 uv6(.clk, .en, .e(v2[0]), .q(v6));
logic [3:0] x7 = v6; always_ff @(posedge clk) x7 <= x7 + a;
struct packed {logic [3:0] x, y;} v9 = {4'd15, 4'd6}; lm8 uv9(.clk, .en, .e(a), .q(v9.x)); lm8 wv9(.clk, .en, .e(x7), .q(v9.y));
logic [3:0] x10 = x7; always_ff @(posedge clk) x10 <= x10 + a;
logic [3:0] x11; always_ff @(negedge x10[0]) x11 <= x11 + 1;
iv13 v13(); lm12 uv13(.clk, .en, .e(x11), .q(v13.s));
logic [3:0] v15 [2]; lm14 uv15(.clk, .en, .e(v9.y), .q(v15[0])); lm14 wv15(.clk, .en, .e(v9.x), .q(v15[1]));
logic [3:0] x16 = v13.s; always_ff @(posedge clk) x16 <= x16 + a;
assign o = {v2[0], v2[1], v6, x7, v9.x, v9.y, x10, x11, v13.s, v15[0], v15[1], x16}; endmodule
