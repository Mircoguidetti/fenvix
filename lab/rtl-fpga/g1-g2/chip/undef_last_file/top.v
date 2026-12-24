// file 2: uses it, then removes it at the end of the file (local macro)
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `TB_N;
endmodule
`undef TB_N
