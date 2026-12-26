// t - clk=2
module t(input clk, input [9:0] a, output reg [7:0] y); reg [7:0] s[0:255]; integer i; real x; initial for(i=0;i<256;i=i+1) begin x=127.0*$sin(2.0*3.14159265*i/256.0); s[i]=128+$rtoi(x); end always @(posedge clk) y<=a[9]?~s[a[7:0]]:s[a[8]?~a[7:0]:a[7:0]]; endmodule
