module k9(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic [7:0] m [16]; always @(posedge clk) if (en) m[i] = a; always @(posedge clk2) q <= m[b[3:0]]; assign o = m[i];
endmodule
