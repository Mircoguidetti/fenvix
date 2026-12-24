//C clk=2
module g6_87(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [29:0] o);
 reg g1l; always @* if (!clk) g1l = en; wire g1 = clk & g1l;
 reg [5:0] q2;
 always @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 5; else if ((sel | en)) q2 <= e;
 reg [5:0] m3 [0:3];
 always @(posedge clk) if (~sel) m3[b[1:0]] <= e;
 reg [5:0] r5; always @* if (!clk) r5 = m3[a[1:0]];
 reg [5:0] m6 [0:3];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m6[k] <= k;  end else for (int i7 = 0; i7 < 4; i7++) if (d[i7 % 6]) m6[i7] <= (d & r5) + i7;
 always @(posedge clk) if (a[2]) m6[e[1:0]] <= ({a, e[5:3]} ^ r5);
 always @(posedge clk) for (int i9 = 0; i9 < 4; i9++) if (d[i9 % 6]) m6[i9] <= (r5 + d) + i9;
 reg [5:0] r10; always @(posedge g1) r10 <= m6[e[1:0]];
 reg [5:0] r11; always @(posedge clk) r11 <= m6[e[1:0]];
 reg [5:0] m12 [0:3];
 always @(negedge clk) m12[b[1:0]] <= r11;
 always @(posedge g1) for (int i14 = 0; i14 < 3; i14++) if (e[i14]) m12[d[1:0]][2*i14 +: 2] <= {a, e[5:3]} >> i14;
 reg [5:0] r15; always @(posedge clk) r15 <= m12[a[1:0]];
 assign o = {q2, r5, r10, r11, r15};
endmodule
