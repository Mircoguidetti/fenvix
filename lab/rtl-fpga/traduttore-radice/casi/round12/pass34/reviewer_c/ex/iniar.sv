module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] m [0:3]; integer i; initial for (i=0;i<4;i=i+1) m[i] = i*7; always @(posedge clk) q <= m[a[1:0]]; assign w=m[b[1:0]];
endmodule
