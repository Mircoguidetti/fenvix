module C1_ramo_che_legge(input clk, input [3:0] a, input [3:0] b, input s, output reg [3:0] y);
  reg [3:0] t;
  always @* begin y = a; if (s) t = a; else y = t; t = b; end
endmodule
