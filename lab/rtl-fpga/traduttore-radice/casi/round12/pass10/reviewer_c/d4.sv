module d4(input clk, input [3:0] row, input [2:0] col, input [255:0] mem, output [7:0] q);
 assign q = mem[255 - row*16 - col*2 -: 8];
endmodule
