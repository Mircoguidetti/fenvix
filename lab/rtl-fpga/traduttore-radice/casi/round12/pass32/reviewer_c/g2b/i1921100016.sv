module s0(input clk, input en, input logic [7:0] e, output logic [7:0] q); assign q = e; endmodule
module s1(input clk, input en, input logic [7:0] e = 8'd173, output logic [7:0] q); always_latch if (en) q = e; endmodule
module s2(input clk, input en, input logic [7:0] e = 8'd218, output logic [7:0] q); logic [7:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [87:0] o); logic [7:0] r0;
always_ff @(posedge clk) if (en) r0 <= r0 + 1;
logic [7:0] r1;
always_ff @(posedge clk2) if (en) r1 <= r1 + 1;
logic [7:0] r2 = 8'd208;
initial r2 = 8'd16;
always_ff @(posedge clk2) if (en) r2 <= ~r2;
logic [7:0] w0 = 8'd10;
s0 u0(.clk(clk), .en(en), .e(r2), .q(w0));
logic [7:0] x0 = w0; always_ff @(posedge clk) x0 <= x0 ^ a;
logic [7:0] z0; always_latch if (en) z0 = r0;
logic [7:0] w1;
s1 u1(.clk(clk), .en(en), .e(x0), .q(w1));
logic [7:0] y1; always_ff @(posedge r0[0]) y1 <= y1 + 1;
logic [7:0] z1; always_latch if (en) z1 = r2;
logic [7:0] w2;
s2 u2(.clk(clk), .en(en), .e(a), .q(w2));
logic [7:0] x2 = w2; always_ff @(posedge clk) x2 <= x2 ^ a;
assign o = {r0, r1, r2, w0, x0, z0, w1, y1, z1, w2, x2}; endmodule
