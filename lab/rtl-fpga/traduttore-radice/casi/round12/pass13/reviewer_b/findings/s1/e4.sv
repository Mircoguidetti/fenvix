module e4(input clk, input [7:0] a, output logic [7:0] q, r, s); logic [7:0] n; always_ff @(posedge clk) n <= n + 1; 
 always @(posedge n) q <= a; always @(negedge a) r <= n; endmodule
