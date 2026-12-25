module r3(input clk, c, input [7:0] a, b, output [7:0] o, p);
 logic [3:0] q1w; initial q1w <= 0; always @(posedge clk) for (int i = 0; i < 4; i++) if (c) q1w[i] <= a[(i + 1) % 8]; assign o = q1w;
 logic [7:0] x0 = 0, q0; wire [7:0] w0 = x0 ^ a; always @(posedge clk) begin if (c) q0 <= w0; x0 = x0 ^ b; end assign p = q0;
endmodule
