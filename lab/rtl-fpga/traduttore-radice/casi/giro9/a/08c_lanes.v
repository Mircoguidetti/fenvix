// @ lanes - clk=2
module lanes(input clk, input [7:0] we, input [8:0] a, input [63:0] d, output reg [63:0] q);
reg [63:0] m [0:511]; genvar i;
generate for (i = 0; i < 8; i = i + 1) begin : b always @(posedge clk) if (we[i]) m[a][8*i +: 8] <= d[8*i +: 8]; end endgenerate
always @(posedge clk) q <= m[a];
endmodule
