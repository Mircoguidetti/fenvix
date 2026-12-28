module s0(input clk, input en, input logic [2:0] e, output logic [2:0] q); logic [2:0] k; initial k = 3'd3; always_ff @(posedge clk) if (e[0]) k <= ~k; assign q = k; endmodule
module s1(input clk, input en, input logic [2:0] e = 3'd0, output logic [2:0] q); assign q = e; endmodule
module s2(input clk, input en, input logic [2:0] e = 3'd3, output logic [2:0] q); always_latch if (en) q = e; endmodule
module t(input clk, input clk2, input en, input [2:0] a, output [20:0] o); logic [2:0] r0 = 3'd0;
initial r0 = 3'd3;
always_ff @(posedge clk2) r0 <= ~r0;
logic [2:0] r1 = 3'd0;
initial r1 = 3'd7;
always_ff @(posedge clk) if (en) r1 <= r1 + 1;
logic [2:0] w0;
s0 u0(.clk(clk), .en(en), .e(r1), .q(w0));
logic [2:0] w1 = 3'd5;
s1 u1(.clk(clk), .en(en), .e(r0), .q(w1));
logic [2:0] x1 = w1; always_ff @(posedge clk) x1 <= x1 ^ a;
logic [2:0] w2;
s2 u2(.clk(clk), .en(en), .e(r0), .q(w2));
logic [2:0] y2; always_ff @(posedge x1[0]) y2 <= y2 + 1;
assign o = {r0, r1, w0, w1, x1, w2, y2}; endmodule
