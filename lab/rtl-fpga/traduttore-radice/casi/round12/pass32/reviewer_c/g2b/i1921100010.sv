module s0(input clk, input en, input logic [2:0] e = 3'd7, output logic [2:0] q); assign q = e; endmodule
module s1(input clk, input en, input logic [2:0] e, output logic [2:0] q); logic [2:0] k = 3'd3; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module t(input clk, input clk2, input en, input [2:0] a, output [14:0] o); logic [2:0] r0 = 3'd3;
always_ff @(negedge clk) if (en) r0 <= a ^ r0;
logic [2:0] r1;
initial r1 = 3'd5;
always_ff @(posedge clk) r1 <= r1 + 1;
logic [2:0] w0;
s0 u0(.clk(clk), .en(en), .e(a), .q(w0));
logic [2:0] w1;
s1 u1(.clk(clk), .en(en), .e(w0), .q(w1));
logic [2:0] z1; always_latch if (en) z1 = r0;
assign o = {r0, r1, w0, w1, z1}; endmodule
