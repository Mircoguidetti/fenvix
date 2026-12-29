module t(input clk, input [3:0] a, input [3:0] b, output reg q, output [3:0] w);
  reg [3:0] m [0:3]; always @* begin m[a[2:1]] = {2'b0,b[1:0]}; q = |(a & m[a[2:1]]); m[a[2:1]][0] = a[3]; end assign w = m[a[2:1]];
endmodule
