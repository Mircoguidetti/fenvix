module p2(input clk, input [7:0] a, input [7:0] n, output logic [7:0] q, r); 
 always @(a[4]) q = n; always @(a[4]) r = a; endmodule
