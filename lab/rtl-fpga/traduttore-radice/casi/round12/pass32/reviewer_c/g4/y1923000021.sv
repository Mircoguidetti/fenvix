module lm1(input clk, input en, input logic [1:0] e, output logic [1:0] q); initial q = 2'd1; always_ff @(posedge clk) if (en) q <= e; endmodule
module wm2(input clk, input en, input logic [1:0] e = 2'd0, output logic [1:0] q); logic [1:0] x = 2'd3; lm1 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module lm4(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] k; initial k = 2'd0; always_latch if (en) k = e; assign q = k; endmodule
module t(input clk, input en, input logic [1:0] a, output [7:0] o); logic [1:0] v3; wm2 uv3(.clk, .en, .e(a), .q(v3));
logic [3:0] v5; lm4 uv5(.clk, .en, .e(v3), .q(v5[1:0])); lm4 wv5(.clk, .en, .e(v3), .q(v5[2 +: 2]));
logic [1:0] x6 = v5[3:2]; always_ff @(posedge clk) x6 <= x6 + a;
assign o = {v3, v5[1:0], v5[3:2], x6}; endmodule
