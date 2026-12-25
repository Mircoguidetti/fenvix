module case_700000137(input clk, c, input [7:0] a, b, output [15:0] o, output [7:0] z);
 wire v0 = 0; wire w0 = !v0; logic [7:0] q0; initial begin if (w0) q0 = 8'd132; end always_ff @(posedge clk) q0 <= q0 ^ a;
 logic [39:0] q1w; logic [7:0] q1; initial q1w <= 5; always @(posedge clk) for (int i = 0; i < 40; i++) q1w[i] <= i > 0 ? q1w[i-1] : c; assign q1 = 8'(q1w >> 9);
 assign o = {q0, q1}; assign z = q1 & a;
endmodule
