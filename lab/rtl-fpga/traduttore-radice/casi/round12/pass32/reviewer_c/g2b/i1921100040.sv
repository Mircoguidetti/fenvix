module s0(input clk, input en, input logic [7:0] e = 8'd172, output logic [7:0] q); logic [7:0] k = 8'd44; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [23:0] o); logic [7:0] r0;
initial r0 <= 8'd140;
always_ff @(posedge clk2) r0 <= a;
logic [7:0] w0;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [7:0] x0 = w0; always_ff @(posedge clk) x0 <= x0 ^ a;
assign o = {r0, w0, x0}; endmodule
