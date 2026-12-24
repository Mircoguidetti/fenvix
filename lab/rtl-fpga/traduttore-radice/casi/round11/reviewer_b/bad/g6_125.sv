//C clk=2,clk2=4@1
module g6_125(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [44:0] o);
 reg [8:0] m1 [0:1][0:1];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m1[k][0] <= k * 3 + 1; for (int k = 0; k < 2; k++) m1[k][1] <= 0; end else if (sel) m1[b[1]][e[1]] <= (e - {a, e[8:3]});
 always @(posedge clk) begin if (sel) m1[a[0]][d[0]][3:0] <= d; if ((a[2] | sel)) m1[a[0]][d[0]][8:4] <= (e + {a, e[8:3]}); end
 wire [8:0] r4 = m1[b[1]][a[2]];
 wire [8:0] r5 = m1[a[0]][a[2]];
 reg [8:0] m6 [0:4];
 always @(posedge clk) for (int i7 = 0; i7 < 5; i7++) if (e[i7 % 9]) m6[i7] <= d + i7;
 always @(posedge clk) if (d[0]) m6[e[2:0]] <= (r5 & e);
 reg [8:0] r9; always @* if (!clk) r9 = m6[(a[2:0] % 5)];
 wire [8:0] r10 = m6[(d[2:0] % 5)];
 reg [8:0] q11;
 always @(posedge clk) if (en) q11[a[0] +: 2] <= q11 + r5;
 always @(posedge clk) if (~sel) q11[4] <= r5;
 always @(posedge clk) if (~sel) q11[a[0] +: 2] <= q11 + (r4 - d);
 assign o = {r4, r5, r9, r10, q11};
endmodule
