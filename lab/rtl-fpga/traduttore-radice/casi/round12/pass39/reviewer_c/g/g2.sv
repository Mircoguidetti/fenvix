// async reset and set per element, border = other clock domain register via wire; always @(*) old style, reg [] packed 2D descending from nonzero
module g2(input clk, input ck2, input rn, input [3:0] a, output [31:0] o, output reg [3:0] z);
 reg [8:1][3:0] v; reg [3:0] s; always @(posedge ck2) s <= a; always @(*) v[1] = s ^ v[8];
 genvar g; generate for (g=2;g<=8;g=g+1) begin:x always @(posedge clk or negedge rn) if (!rn) v[g]<=g; else if (v[g-1][0]) v[g]<=v[g-1]+v[g]; end endgenerate
 always @(posedge ck2) z <= v[a[2:0]+1]; assign o=v;
endmodule
