//C clk=2,clk2=6@1
module g6n_194(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [29:0] o);
 reg [5:0] m1 [0:4];
 always @(posedge clk) begin if (a[2]) m1[(a[2:0] % 5)][2:0] <= {a, e[5:3]}; if (~d[0]) m1[(a[2:0] % 5)][5:3] <= (d + d); end
 always @(posedge clk) begin if (~d[0]) m1[(e[2:0] % 5)] <= (e & {a, e[5:3]}); if (a[2]) m1[(a[2:0] % 5)] <= e; end
 always @(posedge clk) for (int i4 = 0; i4 < 3; i4++) if (d[i4]) m1[(a[2:0] % 5)][2*i4 +: 2] <= (e + {a, e[5:3]}) >> i4;
 wire [5:0] r5 = m1[2];
 reg [5:0] r6; always @(negedge clk) r6 <= m1[d[2:0]];
 reg [5:0] q7;
 always @(posedge clk) if (e[1]) q7 <= q7 + ({a, e[5:3]} + d);
 reg [5:0] q8;
 always @(posedge clk) q8 <= q8 + d;
 reg [5:0] m9 [0:2][0:1];
 always @(posedge clk) begin if ((a[2] & d[0])) m9[2][en] <= q8; if (en) m9[(a[1:0] % 3)][a[2]] <= d; end
 always @(posedge clk) for (int i11 = 0; i11 < 3; i11++) if (d[i11]) m9[d[1:0]][sel][2*i11 +: 2] <= r5 >> i11;
 wire [5:0] r12 = m9[2][en];
 assign o = {r5, r6, q7, q8, r12};
endmodule
