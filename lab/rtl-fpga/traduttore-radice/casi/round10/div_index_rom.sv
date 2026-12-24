module div_index_rom(input clk, input [7:0] x, output reg [7:0] y);
 reg [7:0] rom [0:7]; initial begin rom[0]=3; rom[1]=9; rom[2]=27; rom[3]=81; rom[4]=5; rom[5]=6; rom[6]=7; rom[7]=8; end
 always @(posedge clk) y <= rom[x / 10];
endmodule
