module case_700000101_i1(input clk, c, input [15:0] a, b, output [15:0] o); wire k1 = ~clk; logic [15:0] q1 = 0; always_ff @(posedge clk iff b[0] or negedge k1 iff c) q1 <= q1 + (a ^ b); assign o = q1; endmodule
module case_700000101_i2(input clk, c, input [15:0] a, b, output [15:0] o); logic [63:0] q2w; logic [15:0] q2; initial q2w <= 3; always @(posedge clk) for (int i = 0; i < 64; i++) q2w[i] <= i > 0 ? q2w[i-1] : c; assign q2 = 16'(q2w >> 18); assign o = q2; endmodule
module case_700000101(input clk, c, input [15:0] a, b, output [47:0] o, output [15:0] z);
 wire v0 = 1; wire w0 = ~v0; logic [15:0] q0; initial begin q0 <= {16{w0}}; end always_ff @(posedge clk) q0 <= q0 ^ b;
 wire [15:0] q1; case_700000101_i1 i1(.clk(clk), .c(c), .a(a), .b(b), .o(q1));
 wire [15:0] q2; case_700000101_i2 i2(.clk(clk), .c(c), .a(a), .b(b), .o(q2));
 assign o = {q0, q1, q2}; assign z = q2 & a;
endmodule
