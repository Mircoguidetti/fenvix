module case_291000014(input clk, c, input [7:0] a, b, output [23:0] o, output [7:0] z);
 wire v0 = 1; wire w0 = ~v0; logic [7:0] q0; initial begin for (int i = 0; i < 8; i++) q0[i] = w0 ^ (i > 1); end always_ff @(posedge clk) q0 <= q0 - a;
 wire k1 = ~clk; logic [7:0] q1 = 0; always_ff @(posedge clk iff b[0] or posedge k1) q1 <= q1 + (a - b);
 logic [39:0] q2w; logic [7:0] q2; initial q2w <= 4; always @(posedge clk) for (int i = 0; i < 40; i++) if (c) q2w[i] <= a[(i + 1) % 8]; assign q2 = 8'(q2w >> 28);
 assign o = {q0, q1, q2}; assign z = q2 ^ a;
endmodule
