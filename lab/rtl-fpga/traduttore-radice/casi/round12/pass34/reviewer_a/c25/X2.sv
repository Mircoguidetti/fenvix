module t(input clk, input e, input [3:0] a, input [3:0] b, output [3:0] w);
  reg [3:0] m [0:3]; initial for (int i=0;i<4;i++) m[i] = 4'(i*5+2); always @(posedge clk) if (e) m[a[2:1]][1:0] = b[1:0]; assign w = m[a[2:1]];
endmodule
