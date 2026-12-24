module k02_wr_part_down(input clk, input [3:0] i, input [3:0] d, output reg [11:0] q); always @(posedge clk) if (i > 2 && i < 12) q[i -: 4] <= d; endmodule
