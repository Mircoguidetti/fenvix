module s0(input clk, input en, input logic [2:0] e = 3'd3, output logic [2:0] q); always_ff @(posedge clk) q <= e; endmodule
module s1(input clk, input en, input logic [2:0] e = 3'd7, output logic [2:0] q); logic [2:0] k; initial k = 3'd2; always_ff @(posedge clk) if (e[0]) k <= ~k; assign q = k; endmodule
module s2(input clk, input en, input logic [2:0] e, output logic [2:0] q); logic [2:0] k; initial k = 3'd4; always_ff @(posedge clk) if (e[0]) k <= ~k; assign q = k; endmodule
module t(input clk, input clk2, input en, input [2:0] a, output [17:0] o); logic [2:0] r0;
initial r0 = 3'd2;
always_ff @(posedge clk) if (en) r0 <= ~r0;
logic [2:0] w0;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [2:0] y0; always_ff @(posedge w0[0]) y0 <= y0 + 1;
logic [2:0] w1;
s1 u1(.clk(clk), .en(en), .e(r0), .q(w1));
logic [2:0] x1 = w1; always_ff @(posedge clk) x1 <= x1 ^ a;
logic [2:0] w2;
s2 u2(.clk(clk), .en(en), .e(a), .q(w2));
assign o = {r0, w0, y0, w1, x1, w2}; endmodule
