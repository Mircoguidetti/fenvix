module s0(input clk, input en, input logic [2:0] e = 3'd4, output logic [2:0] q); logic [2:0] k = 3'd7; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module s1(input clk, input en, input logic [2:0] e = 3'd4, output logic [2:0] q); logic [2:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module s2(input clk, input en, input logic [2:0] e, output logic [2:0] q); assign q = e; endmodule
module t(input clk, input clk2, input en, input [2:0] a, output [17:0] o); logic [2:0] r0;
always_ff @(negedge clk) r0 <= r0 + 1;
logic [2:0] r1 = 3'd4 ^ 3'(0);
always_ff @(negedge clk) if (en) r1 <= ~r1;
logic [2:0] r2 = 3'd7;
always_ff @(negedge clk) if (en) r2 <= a ^ r2;
logic [2:0] w0 = 3'd6;
s0 u0(.clk(clk), .en(en), .e(a), .q(w0));
logic [2:0] w1;
s1 u1(.clk(clk), .en(en), .e(w0), .q(w1));
logic [2:0] w2;
s2 u2(.clk(clk), .en(en), .e(r1), .q(w2));
assign o = {r0, r1, r2, w0, w1, w2}; endmodule
