module t_n8(input clk, input [7:0] d,
 output reg [7:0] q); //CLK clk=2
`define X(a, b=3) a+b
 always @(posedge clk) q <= `X(d) ^ `X(d,`__LINE__); // cafÃ© ÿ
endmodule
