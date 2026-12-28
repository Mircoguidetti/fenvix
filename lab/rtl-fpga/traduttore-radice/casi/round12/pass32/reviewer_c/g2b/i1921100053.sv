module s0(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module s1(input clk, input en, input logic [7:0] e = 8'd75, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module s2(input clk, input en, input logic [7:0] e = 8'd219, output logic [7:0] q); logic [7:0] k = 8'd101; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [39:0] o); logic [7:0] r0 = 8'd226 ^ 8'(39);
always_ff @(negedge clk) if (en) r0 <= a;
logic [7:0] w0 = 8'd111;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [7:0] w1;
s1 u1(.clk(clk), .en(en), .e(r0), .q(w1));
logic [7:0] w2;
s2 u2(.clk(clk), .en(en), .e(a), .q(w2));
logic [7:0] y2; always_ff @(posedge w0[0]) y2 <= y2 + 1;
assign o = {r0, w0, w1, w2, y2}; endmodule
