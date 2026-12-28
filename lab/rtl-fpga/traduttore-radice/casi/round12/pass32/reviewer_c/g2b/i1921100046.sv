module s0(input clk, input en, input logic [0:0] e, output logic [0:0] q); logic [0:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module s1(input clk, input en, input logic [0:0] e = 1'd1, output logic [0:0] q); logic [0:0] k = 1'd0; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module t(input clk, input clk2, input en, input [0:0] a, output [4:0] o); logic [0:0] r0 = 1'd0;
initial r0 = 1'd0;
always_ff @(negedge clk) if (en) r0 <= a;
logic [0:0] r1;
initial r1 = 1'd1;
always_ff @(posedge clk2) if (en) r1 <= ~r1;
logic [0:0] w0 = 1'd1;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [0:0] x0 = w0; always_ff @(posedge clk) x0 <= x0 ^ a;
logic [0:0] w1;
s1 u1(.clk(clk), .en(en), .e(r1), .q(w1));
assign o = {r0, r1, w0, x0, w1}; endmodule
