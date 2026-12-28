module s0(input clk, input en, input logic [7:0] e = 8'd100, output logic [7:0] q); always_latch if (en) q = e; endmodule
module s1(input clk, input en, input logic [7:0] e = 8'd166, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [63:0] o); logic [7:0] r0;
initial r0 <= 8'd25;
always_ff @(negedge clk) if (en) r0 <= ~r0;
logic [7:0] r1 = 8'd248;
initial r1 = 8'd40;
always_ff @(negedge clk) r1 <= ~r1;
logic [7:0] r2 = 8'd136 ^ 8'(248);
always_ff @(posedge clk2) r2 <= r2 + 1;
logic [7:0] w0 = 8'd83;
s0 u0(.clk(clk), .en(en), .e(r2), .q(w0));
logic [7:0] y0; always_ff @(posedge w0[0]) y0 <= y0 + 1;
logic [7:0] z0; always_latch if (en) z0 = r1;
logic [7:0] w1 = 8'd228;
s1 u1(.clk(clk), .en(en), .e(z0), .q(w1));
logic [7:0] x1 = w1; always_ff @(posedge clk) x1 <= x1 ^ a;
assign o = {r0, r1, r2, w0, y0, z0, w1, x1}; endmodule
