module case_765000003_i2(input clk, c, input [3:0] a, b, output [3:0] o); logic [3:0] q2w; logic [3:0] q2; initial q2w <= 7; always @(posedge clk) for (int i = 0; i < 4; i++) q2w[i] <= i > 0 ? q2w[i-1] : c; assign q2 = 4'(q2w >> 0); assign o = q2; endmodule
module case_765000003(input clk, c, input [3:0] a, b, output [11:0] o, output [3:0] z);
 logic [3:0] x0 = 0, q0; wire [3:0] w0 = x0 ^ a; always @(posedge clk) begin if (c) q0 <= w0; x0 = x0 - a; end
 wire v1 = 0; wire w1 = !v1; logic [3:0] q1; initial begin if (w1) q1 = 4'd0; end always_ff @(posedge clk) q1 <= q1 - (a + b);
 wire [3:0] q2; case_765000003_i2 i2(.clk(clk), .c(c), .a(a), .b(b), .o(q2));
 assign o = {q0, q1, q2}; assign z = q2 ^ a;
endmodule
