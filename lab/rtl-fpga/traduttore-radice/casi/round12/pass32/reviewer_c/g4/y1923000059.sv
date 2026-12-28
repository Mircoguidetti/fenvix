module lm1(input clk, input en, input logic [7:0] e = 8'd171, output logic [7:0] q); logic [7:0] k = 8'd245; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module wm2(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] x; lm1 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module wm3(input clk, input en, input logic [7:0] e, output logic [7:0] q); wm2 u(.clk, .en, .e(e), .q(q)); endmodule
module lm5(input clk, input en, input logic [7:0] e = 8'd177, output logic [7:0] q); initial q = 8'd248; always_ff @(posedge clk) if (en) q <= e; endmodule
interface iv6; logic [7:0] s = 8'd19; endinterface
module lm7(input clk, input en, input logic [7:0] e = 8'd86, output logic [7:0] q); logic [7:0] k = 8'd240; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module lm11(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] k; initial k = 8'd74; always_latch if (en) k = e; assign q = k; endmodule
module lm13(input clk, input en, input logic [7:0] e, output logic [7:0] q); assign q = ~e; endmodule
module wm14(input clk, input en, input logic [7:0] e = 8'd195, output logic [7:0] q); logic [7:0] x = 8'd152; lm13 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module t(input clk, input en, input logic [7:0] a, output [79:0] o); logic [1:0][7:0] v4; for (genvar g = 0; g < 2; g++) begin : Gv4 logic [7:0] z = 8'(g + 4); wm3 u(.clk, .en, .e(a), .q(z)); assign v4[g] = z; end
iv6 v6(); lm5 uv6(.clk, .en, .e(a), .q(v6.s));
logic [1:0][7:0] v8; lm7 uv8[1:0](.clk, .en, .e({a, a}), .q(v8));
logic [7:0] x9 = v8[0]; always_ff @(posedge clk) x9 <= x9 + a;
logic [7:0] x10; always_ff @(negedge x9[0]) x10 <= x10 + 1;
struct packed {logic [7:0] x, y;} v12; lm11 uv12(.clk, .en, .e(v8[0]), .q(v12.x)); lm11 wv12(.clk, .en, .e(x10), .q(v12.y));
logic [7:0] v15; wm14 uv15(.clk, .en, .e(v12.y), .q(v15));
assign o = {v4[0], v4[1], v6.s, v8[0], v8[1], x9, x10, v12.x, v12.y, v15}; endmodule
