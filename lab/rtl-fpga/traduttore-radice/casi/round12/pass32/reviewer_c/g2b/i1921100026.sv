module s0(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module s1(input clk, input en, input logic [7:0] e = 8'd88, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [47:0] o); logic [7:0] r0 = 8'd190;
initial r0 = 8'd28;
always_ff @(negedge clk) r0 <= a;
logic [7:0] w0 = 8'd105;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [7:0] x0 = w0; always_ff @(posedge clk) x0 <= x0 ^ a;
logic [7:0] y0; always_ff @(posedge r0[0]) y0 <= y0 + 1;
logic [7:0] w1;
s1 u1(.clk(clk), .en(en), .e(r0), .q(w1));
logic [7:0] z1; always_latch if (en) z1 = w0;
assign o = {r0, w0, x0, y0, w1, z1}; endmodule
