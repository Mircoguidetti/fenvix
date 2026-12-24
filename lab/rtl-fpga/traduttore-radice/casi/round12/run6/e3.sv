module e3 #(parameter P=1) (input clk, input [3:0] a, b, output reg [3:0] y, z, w); reg [3:0] k;
  always @(a or b) y = a ^ b; always @(a) z = a ^ b; 
  generate if (P) begin always @(/*AS*/a or k) begin k = a; w = k; end end endgenerate endmodule
