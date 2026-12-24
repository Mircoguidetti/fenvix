module e4(input clk, input rst_n, input e, input [7:0] a, input [1:0] c, output [7:0] y, output [7:0] w);
  reg [7:0] m [0:3]; integer i;
  always @(posedge clk or negedge rst_n) if (!rst_n) for (i=0;i<4;i=i+1) m[i][3:0] = 5; else if (e) m[c][3:0] = a[3:0];
  always @(posedge clk) m[c^1][7:4] = m[c][3:0];
  assign y = m[c]; assign w = m[0]^m[3];
endmodule
