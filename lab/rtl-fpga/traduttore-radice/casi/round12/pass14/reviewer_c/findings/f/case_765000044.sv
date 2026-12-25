module case_765000044(input clk, c, input [7:0] a, b, output [15:0] o, output [7:0] z);
 logic [7:0] x0 = 0, q0; wire [7:0] w0 = x0 ^ a; always @(posedge clk) begin if (c) q0 <= w0; x0 = x0 ^ b; end
 logic [3:0] q1w; logic [7:0] q1; initial q1w <= 0; always @(posedge clk) for (int i = 0; i < 4; i++) if (c) q1w[i] <= a[(i + 1) % 8]; assign q1 = 8'(q1w >> 0);
 assign o = {q0, q1}; assign z = q1 ^ a;
endmodule
