//clk M2c clk=2
`define COMB(list) always @(list)
module M2c(input clk, input [3:0] a, output reg [3:0] y);
  wire bypass = 1'b0;
  `COMB(bypass) if (bypass) y = a; else y = ~a;
endmodule
