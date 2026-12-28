module s0(input clk, input en, input logic [0:0] e, output logic [0:0] q); logic [0:0] k = 1'd1; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module s1(input clk, input en, input logic [0:0] e, output logic [0:0] q); assign q = e; endmodule
module s2(input clk, input en, input logic [0:0] e, output logic [0:0] q); always_latch if (en) q = e; endmodule
module t(input clk, input clk2, input en, input [0:0] a, output [5:0] o); logic [0:0] r0;
initial r0 = 1'd1;
always_ff @(posedge clk2) if (en) r0 <= ~r0;
logic [0:0] w0;
s0 u0(.clk(clk), .en(en), .e(a), .q(w0));
logic [0:0] z0; always_latch if (en) z0 = r0;
logic [0:0] w1 = 1'd0;
s1 u1(.clk(clk), .en(en), .e(w0), .q(w1));
logic [0:0] w2;
s2 u2(.clk(clk), .en(en), .e(a), .q(w2));
logic [0:0] z2; always_latch if (en) z2 = w0;
assign o = {r0, w0, z0, w1, w2, z2}; endmodule
