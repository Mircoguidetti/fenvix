// t - clk=2
module t #(parameter F="/tmp/rev_g30_b/findings/m/rom.hex", parameter S="ABC")(input clk, input [3:0] a, output reg [7:0] q, output [7:0] r, output [23:0] s); reg [7:0] m[0:15]; initial if(F!="") $readmemh(F,m,4,11); always @(posedge clk) q<=m[a]; assign r=S[15:8]^{a,a}, s=S; endmodule
