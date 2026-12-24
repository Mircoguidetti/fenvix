// @ tdp_beg8 - clk=2
module tdp_beg8(input clk, input [7:0] wea, input [11:0] a, input [63:0] da, output reg [63:0] qa);
reg [63:0] m [0:4095]; genvar i; generate for (i = 0; i < 8; i = i + 1) begin : b always @(posedge clk) if (wea[i]) m[a][8*i +: 8] <= da[8*i +: 8]; end endgenerate
always @(posedge clk) qa <= m[a];
endmodule
