//C clk=2,clk2=2
module g6_73(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [7:0] o);
 reg g1l; always @* if (!clk) g1l = a[2]; wire g1 = clk & g1l;
 reg [7:0] m2 [0:2];
 always @(posedge clk) for (int i3 = 0; i3 < 4; i3++) if (d[i3]) m2[(d[1:0] % 3)][2*i3 +: 2] <= (e - e) >> i3;
 always @(posedge g1) if (sel) m2[2] <= d;
 reg [7:0] r5; always @(posedge g1) r5 <= m2[(e[1:0] % 3)];
 assign o = {r5};
endmodule
