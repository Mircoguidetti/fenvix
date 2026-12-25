module case_700000280_i1(input clk, c, input [3:0] a, b, output [3:0] o); logic [39:0] q1w; logic [3:0] q1; initial q1w <= 7; always @(posedge clk) for (int i = 0; i < 40; i++) q1w[i] <= b[i % 4]; assign q1 = 4'(q1w >> 11); assign o = q1; endmodule
module case_700000280(input clk, c, input [3:0] a, b, output [11:0] o, output [3:0] z);
 wire v0 = 0; wire w0 = !v0; logic [3:0] q0; initial begin if (w0) q0 = 4'd11; end always_ff @(posedge clk) q0 <= q0 - (a ^ b);
 wire [3:0] q1; case_700000280_i1 i1(.clk(clk), .c(c), .a(a), .b(b), .o(q1));
 logic e2; wire e2w = e2; logic [3:0] q2; initial begin e2 <= 1; end always_ff @(posedge clk) if (e2) q2 <= (a - b);
 assign o = {q0, q1, q2}; assign z = q2 & a;
endmodule
