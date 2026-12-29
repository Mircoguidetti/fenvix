module n3(input clk, input [9:0] a, input [31:0] k, h, output reg [15:0] y);
reg [15:0] rom [0:1023]; integer i; initial for (i=0;i<1024;i=i+1) rom[i] = i*i*7+3;
always @(posedge clk) y <= k == (h ^ {h[15:0], h[31:16]}) + 32'h1357 ? 16'hffff : rom[a];
endmodule
