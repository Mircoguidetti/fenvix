module k15(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 wire ci = ~clk; always_ff @(posedge ci) q <= a; always_ff @(negedge ci) o <= q + b;
endmodule
