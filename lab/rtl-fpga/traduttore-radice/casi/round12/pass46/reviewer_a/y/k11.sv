module k11(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 always @(posedge clk or posedge clk2) q <= q + 1; always @(clk) o = a;
endmodule
