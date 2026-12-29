module i3(input clk, input [9:0] a, output reg [15:0] y);
reg [15:0] rom [0:1023]; integer i; initial for (i=0;i<1024;i=i+1) rom[i] = i*i*7+3;
always @(posedge clk) y <= rom[a];
endmodule
