module lm1(input clk, input en, input logic [1:0] e, output logic [1:0] q); always_ff @(negedge clk) if (e[0]) q <= q + 1; endmodule
module lm3(input clk, input en, input logic [1:0] e = 2'd1, output logic [1:0] q); always_ff @(negedge clk) if (e[0]) q <= q + 1; endmodule
module wm4(input clk, input en, input logic [1:0] e = 2'd3, output logic [1:0] q = 2'd1); lm3 u(.clk, .en, .e(e), .q(q)); endmodule
module lm6(input clk, input en, input logic [1:0] e = 2'd3, output logic [1:0] q); logic [1:0] k; initial k = 2'd3; always_latch if (en) k = e; assign q = k; endmodule
module t(input clk, input en, input logic [1:0] a, output [7:0] o); logic [1:0] v2; lm1 uv2(.clk, .en, .e(a), .q(v2));
logic [1:0][1:0] v5 = {2'd1, 2'd3}; wm4 uv5[1:0](.clk, .en, .e({a, a}), .q(v5));
logic [1:0] v7; lm6 uv7(.clk, .en, .e(v5[0]), .q(v7));
assign o = {v2, v5[0], v5[1], v7}; endmodule
