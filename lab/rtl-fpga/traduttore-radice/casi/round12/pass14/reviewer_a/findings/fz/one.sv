module t(input clk, c, input [7:0] a, b, output [7:0] o);
 logic [39:0] q0w; initial q0w <= 1; always @(posedge clk) for (int i = 0; i < 40; i++) q0w[i] <= i > 0 ? q0w[i-1] : c; assign o = 8'(q0w >> 8);
endmodule
