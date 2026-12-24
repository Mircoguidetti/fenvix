module e1(input clk, input rst, input [3:0] a, input [2:0] c, output reg [3:0] q, output reg [3:0] y);
  reg [3:0] m [0:3];
  always @* begin m[0][5:2] = a; m[0][1:0] = a[1:0]; m[1]=a; m[2]=~a; m[3]=0; end
  always @(posedge clk) q <= m[c[1:0]];
  always @* y = m[c[1:0]] ^ q;
endmodule
