// two instances, a table written by column, position counted from the end
module d1(input clk, input [1:0] row, input [2:0] be, input [23:0] d, output [95:0] q, output [7:0] r);
 logic [95:0] mem;
 for (genvar b = 0; b < 3; b++) always_ff @(posedge clk) if (be[b]) mem[95 - (row*24 + b*8) -: 8] <= d[8*b +: 8];
 assign q = mem; assign r = mem[(row*3 + 2)*8 - 1 -: 8];
endmodule
