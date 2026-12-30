module k5(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 always_ff @(posedge clk) q <= a * b; always_ff @(negedge clk) o <= q + a; 
endmodule
