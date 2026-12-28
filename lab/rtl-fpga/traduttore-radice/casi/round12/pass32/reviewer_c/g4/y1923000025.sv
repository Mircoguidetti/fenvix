module lm1(input clk, input en, input logic [3:0] e, output logic [3:0] q); assign q = ~e; endmodule
module wm2(input clk, input en, input logic [3:0] e, output logic [3:0] q); logic [3:0] x; lm1 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module wm3(input clk, input en, input logic [3:0] e, output logic [3:0] q); logic [3:0] x = 4'd0; wm2 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module lm6(input clk, input en, input logic [3:0] e = 4'd11, output logic [3:0] q); logic [3:0] k = 4'd0; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module wm7(input clk, input en, input logic [3:0] e = 4'd13, output logic [3:0] q); lm6 u(.clk, .en, .e(e), .q(q)); endmodule
module lm9(input clk, input en, input logic [3:0] e, output logic [3:0] q); assign q = ~e; endmodule
module lm11(input clk, input en, input logic [3:0] e = 4'd12, output logic [3:0] q = 4'd7); always_ff @(negedge clk) if (e[0]) q <= q + 1; endmodule
module t(input clk, input en, input logic [3:0] a, output [35:0] o); logic [7:0] v4 = 8'd22; wm3 uv4(.clk, .en, .e(a), .q(v4[3:0])); wm3 wv4(.clk, .en, .e(a), .q(v4[4 +: 4]));
logic [3:0] x5 = v4[7:4]; always_ff @(posedge clk) x5 <= x5 + a;
logic [1:0][3:0] v8 = {4'd12, 4'd4}; wm7 uv8[1:0](.clk, .en, .e({v4[7:4], x5}), .q(v8));
logic [3:0] v10 [2] = '{4'd11, 4'd3}; lm9 uv10(.clk, .en, .e(v8[0]), .q(v10[0])); lm9 wv10(.clk, .en, .e(a), .q(v10[1]));
logic [3:0] v12 = 4'd14; lm11 uv12(.clk, .en, .e(x5), .q(v12));
logic [3:0] x13 = v8[0]; always_ff @(posedge clk) x13 <= x13 + a;
assign o = {v4[3:0], v4[7:4], x5, v8[0], v8[1], v10[0], v10[1], v12, x13}; endmodule
