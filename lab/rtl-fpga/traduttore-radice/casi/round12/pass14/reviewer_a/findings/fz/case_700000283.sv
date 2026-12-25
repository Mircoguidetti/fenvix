module case_700000283(input clk, c, input [2:0] a, b, output [5:0] o, output [2:0] z);
 logic [7:0] q0w; logic [2:0] q0; initial q0w <= 3; always @(posedge clk) for (int i = 0; i < 8; i++) q0w[i] <= i > 0 ? q0w[i-1] : c; assign q0 = 3'(q0w >> 3);
 wire k1 = clk; logic [2:0] q1 = 0; always_ff @(posedge clk iff b[0] or negedge k1 iff c) q1 <= q1 + b;
 assign o = {q0, q1}; assign z = q1 ^ a;
endmodule
