module i1(input clk, input [9:0] a, input [2:0] s, output reg [15:0] y, output [7:0] z);
reg [15:0] rom [0:1023]; integer i; initial for (i=0;i<1024;i=i+1) rom[i] = i*i*7+3;
reg [7:0] w [0:7]; initial begin w[0]=8'h11; w[3]=8'h55; w[7]=8'hf0; end
always @(posedge clk) y <= rom[a];
always @(posedge clk) if (a == 10'h155) w[2] <= a[7:0] ^ s;
assign z = w[s];
endmodule
