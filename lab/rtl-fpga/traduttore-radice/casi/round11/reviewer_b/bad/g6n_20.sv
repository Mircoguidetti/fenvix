//C clk=2
module g6n_20(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [39:0] o);
 reg [7:0] q1;
 always @(posedge clk) if (d[0]) q1 <= q1 + e;
 reg [7:0] m2 [0:1];
 always @(posedge clk) if (a[2]) m2[en] <= q1;
 always @(negedge clk) for (int i4 = 0; i4 < 2; i4++) if (d[i4 % 8]) m2[i4] <= q1 + i4;
 reg [7:0] r5; always @(posedge clk) r5 <= m2[b[1]];
 reg [7:0] m6 [0:4][0:1];
 always @(posedge clk) if ((d[0] | en)) m6[(d[2:0] % 5)][en] <= q1;
 always @(posedge clk) begin if (~en) m6[4][e[1]] <= (q1 & e); if (e[1]) m6[(e[2:0] % 5)][a[2]] <= d; end
 reg [7:0] r9; always @(posedge clk) r9 <= m6[(e[2:0] % 5)][e[1]];
 reg [7:0] r10; always @(posedge clk) r10 <= m6[1][e[1]];
 reg [7:0] m11 [0:1];
 always @(posedge clk) if (sel) m11[a[0]] <= (r9 - r5);
 always @(posedge clk) for (int i13 = 0; i13 < 4; i13++) if (e[i13]) m11[a[0]][2*i13 +: 2] <= (r5 + e) >> i13;
 reg [7:0] r14; always @(negedge clk) r14 <= m11[a[0]];
 assign o = {q1, r5, r9, r10, r14};
endmodule
