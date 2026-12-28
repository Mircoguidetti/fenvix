module s0(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] k = 8'd103; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module s1(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [31:0] o); logic [7:0] r0;
initial r0 = 8'd63;
always_ff @(posedge clk) r0 <= r0 + 1;
logic [7:0] r1 = 8'd153;
initial r1 = 8'd69;
always_ff @(negedge clk) r1 <= a ^ r1;
logic [7:0] w0;
s0 u0(.clk(clk), .en(en), .e(a), .q(w0));
logic [7:0] w1;
s1 u1(.clk(clk), .en(en), .e(r1), .q(w1));
assign o = {r0, r1, w0, w1}; endmodule
