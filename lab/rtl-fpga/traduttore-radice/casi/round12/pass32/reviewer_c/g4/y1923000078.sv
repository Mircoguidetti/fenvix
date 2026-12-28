module lm1(input clk, input en, input logic [1:0] e, output logic [1:0] q); assign q = ~e; endmodule
module wm2(input clk, input en, input logic [1:0] e, output logic [1:0] q); lm1 u(.clk, .en, .e(e), .q(q)); endmodule
module lm6(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k; endmodule
module wm7(input clk, input en, input logic [1:0] e = 2'd3, output logic [1:0] q); logic [1:0] x; lm6 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module lm10(input clk, input en, input logic [1:0] e = 2'd0, output logic [1:0] q); logic [1:0] k; initial k = 2'd3; always_latch if (en) k = e; assign q = k; endmodule
module wm11(input clk, input en, input logic [1:0] e = 2'd1, output logic [1:0] q = 2'd2); lm10 u(.clk, .en, .e(e), .q(q)); endmodule
module t(input clk, input en, input logic [1:0] a, output [13:0] o); logic [3:0] v3 = 4'd11; wm2 uv3(.clk, .en, .e(a), .q(v3[1:0])); wm2 wv3(.clk, .en, .e(a), .q(v3[2 +: 2]));
logic [1:0] x4 = v3[1:0]; always_ff @(posedge clk) x4 <= x4 + a;
logic [1:0] x5; always_ff @(negedge v3[3:2]) x5 <= x5 + 1;
logic [1:0] v8 = 2'd1; wm7 uv8(.clk, .en, .e(x4), .q(v8));
logic [1:0] x9; always_ff @(negedge v3[1:0]) x9 <= x9 + 1;
logic [1:0] v12; wm11 uv12(.clk, .en, .e(x9), .q(v12));
assign o = {v3[1:0], v3[3:2], x4, x5, v8, x9, v12}; endmodule
