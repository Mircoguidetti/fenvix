module case_700000112(input clk, c, input [30:0] a, b, output [61:0] o, output [30:0] z);
 logic [63:0] q0w; logic [30:0] q0; initial q0w <= 4; always @(posedge clk) for (int i = 0; i < 64; i++) if (c) q0w[i] <= a[(i + 1) % 31]; assign q0 = 31'(q0w >> 56);
 logic [30:0] x1 = 0, q1; wire [30:0] w1 = x1 ^ a; always @(posedge clk) begin q1 = w1; x1 = x1 + b; end
 assign o = {q0, q1}; assign z = q1 + a;
endmodule
