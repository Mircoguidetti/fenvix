//C clk=2,clk2=4@1
module g6_151(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [23:0] o);
 reg g1l; always @* if (!clk) g1l = ~d[0]; wire g1 = clk & g1l;
 reg [5:0] m2 [0:2];
 always @(posedge g1) begin if (d[0]) m2[(a[1:0] % 3)][2:0] <= e; if (~a[2]) m2[(a[1:0] % 3)][5:3] <= {a, e[5:3]}; end
 always @(posedge clk) for (int i4 = 0; i4 < 3; i4++) if (d[i4]) m2[(e[1:0] % 3)][2*i4 +: 2] <= d >> i4;
 reg [5:0] r5; always @(posedge clk) r5 <= m2[b[1:0]];
 reg [5:0] r6; always @(posedge clk) r6 <= m2[1];
 reg [5:0] q7;
 always @(posedge clk) q7[1] <= q7[1] + r5;
 reg [5:0] q8;
 always @(posedge clk2) q8[2:0] <= q8[2:0] + {a, e[5:3]};
 always @(posedge clk2) q8[5:3] <= (e - q7);
 always @(posedge clk) q8[5:3] <= q8[5:3] + (e ^ r6);
 assign o = {r5, r6, q7, q8};
endmodule
