module t(input clk, input [1:0] a, input [2:0] b, output [3:0] w);
  reg [3:0] m [0:3]; always_comb begin m[0][2:0] = b; m[1][2:0] = ~b; m[2][2:0] = b+1; m[3][2:0]=0; end assign w = m[a];
endmodule
