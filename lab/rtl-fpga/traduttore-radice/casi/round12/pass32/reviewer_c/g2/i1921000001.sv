module s0(input clk, input en, input logic [7:0] e = 8'd118, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module s1(input clk, input en, input logic [7:0] e = 8'd11, output logic [7:0] q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [23:0] o); logic [7:0] r0 = 8'd121 ^ 8'(118);
always_ff @(posedge clk) r0 <= a;
logic [7:0] w0;
s0 u0(.clk(clk), .en(en), .e(a), .q(w0));
logic [7:0] w1;
s1 u1(.clk(clk), .en(en), .e(w0), .q(w1));
assign o = {r0, w0, w1}; endmodule
