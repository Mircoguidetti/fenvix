module t(input clk, c, input [7:0] a, b, output [7:0] o, output logic [7:0] q1);
 logic [39:0] q0w; initial q0w <= 1; always @(posedge clk) for (int i = 0; i < 40; i++) q0w[i] <= i > 0 ? q0w[i-1] : c; assign o = 8'(q0w >> 8);
 wire v1 = 0; wire w1 = !v1; initial q1 <= {8{w1}}; always_ff @(posedge clk) q1 <= q1 + b;
endmodule
