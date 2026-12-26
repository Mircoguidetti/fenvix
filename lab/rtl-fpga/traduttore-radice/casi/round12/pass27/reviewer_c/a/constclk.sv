module top(input clk, input [3:0] a, output logic [3:0] q, output logic [3:0] p);
 wire k = 1'b1; wire n = 1'b0;
 always_ff @(posedge k) q <= a; always_ff @(posedge clk or negedge n) if (!n) p <= a; else p <= p+1;
endmodule
