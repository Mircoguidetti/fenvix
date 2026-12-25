module s01(input clk, input rst, input [31:0] a, input [9:0] wa, ra, input we, output reg [31:0] q, output reg [15:0] hist [0:255], input [7:0] h, input inc);
 reg [31:0] m [0:1023]; integer i;
 always @(posedge clk) begin if (we) m[wa] <= a; q <= m[ra]; if (rst) for (i=0;i<256;i=i+1) hist[i] <= 0; else if (inc) hist[h] <= hist[h] + 1; end endmodule