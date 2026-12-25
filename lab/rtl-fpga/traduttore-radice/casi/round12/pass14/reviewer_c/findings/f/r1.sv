module r1(input clk, c, input [7:0] a, b, output [7:0] o);
 logic [3:0] q1w; initial q1w <= 0; always @(posedge clk) for (int i = 0; i < 4; i++) if (c) q1w[i] <= a[(i + 1) % 8]; assign o = q1w;
endmodule
