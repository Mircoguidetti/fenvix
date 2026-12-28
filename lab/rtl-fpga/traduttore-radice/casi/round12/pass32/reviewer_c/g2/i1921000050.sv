module s0(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] k; initial k = 8'd17; always_ff @(posedge clk) if (e[0]) k <= ~k; assign q = k; endmodule
module s1(input clk, input en, input logic [7:0] e = 8'd134, output logic [7:0] q); logic [7:0] k; initial k = 8'd104; always_ff @(posedge clk) if (e[0]) k <= ~k; assign q = k; endmodule
module s2(input clk, input en, input logic [7:0] e = 8'd42, output logic [7:0] q); assign q = e; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [55:0] o); logic [7:0] r0;
initial r0 = 8'd96;
always_ff @(negedge clk) if (en) r0 <= ~r0;
logic [7:0] r1 = 8'd176;
always_ff @(posedge clk) if (en) r1 <= a;
logic [7:0] w0;
s0 u0(.clk(clk), .en(en), .e(a), .q(w0));
logic [7:0] w1;
s1 u1(.clk(clk), .en(en), .e(r0), .q(w1));
logic [7:0] x1 = w1; always_ff @(posedge clk) x1 <= x1 ^ a;
logic [7:0] y1; always_ff @(posedge w1[0]) y1 <= y1 + 1;
logic [7:0] w2 = 8'd49;
s2 u2(.clk(clk), .en(en), .e(w0), .q(w2));
assign o = {r0, r1, w0, w1, x1, y1, w2}; endmodule
