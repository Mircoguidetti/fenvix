module d5(input clk, input [3:0] row, input [2:0] col, input [255:0] mem, output logic [7:0] q);
 always_ff @(posedge clk) q <= mem[255 - row*16 - col*2 -: 8];
endmodule
