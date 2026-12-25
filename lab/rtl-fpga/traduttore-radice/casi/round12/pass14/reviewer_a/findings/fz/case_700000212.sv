module case_700000212(input clk, c, input [7:0] a, b, output [15:0] o, output [7:0] z);
 logic [39:0] q0w; logic [7:0] q0; initial q0w <= 1; always @(posedge clk) for (int i = 0; i < 40; i++) q0w[i] <= i > 0 ? q0w[i-1] : c; assign q0 = 8'(q0w >> 8);
 wire v1 = 0; wire w1 = !v1; logic [7:0] q1; initial begin q1 <= {8{w1}}; end always_ff @(posedge clk) q1 <= q1 + b;
 assign o = {q0, q1}; assign z = q1 & a;
endmodule
