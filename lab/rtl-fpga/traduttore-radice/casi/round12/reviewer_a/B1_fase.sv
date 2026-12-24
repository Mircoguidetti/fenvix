module k05(input clk, clk2, input s, input [3:0] d, output reg [3:0] q, output reg [3:0] r);
  always @(posedge clk) q <= d; always @(posedge clk2) r <= q; 
endmodule
