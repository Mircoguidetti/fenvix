//C clk=2
module g6n_91(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [32:0] o);
 reg g1l; always @* if (!clk) g1l = sel; wire g1 = clk & g1l;
 reg rx2; always @(posedge clk or negedge rst_n) if (!rst_n) rx2 <= 0; else rx2 <= 1;
 reg [7:0] m3 [0:3];
 always @(negedge clk) m3[e[1:0]] <= {a, e[7:3]};
 always @(posedge clk) begin if (e[1]) m3[b[1:0]][3:0] <= d; if (~rx2) m3[b[1:0]][7:4] <= e; end
 always @(negedge clk) for (int i6 = 0; i6 < 4; i6++) if (d[i6]) m3[d[1:0]][2*i6 +: 2] <= (d ^ d) >> i6;
 reg [7:0] r7; always @(posedge clk) r7 <= m3[d[1:0]];
 wire [7:0] r8 = m3[e[1:0]];
 reg [7:0] q9;
 always @(posedge clk or negedge rst_n) if (!rst_n) q9[3:0] <= 5; else if (en) q9[3:0] <= ({a, e[7:3]} & {a, e[7:3]});
 always @(posedge clk or negedge rst_n) if (!rst_n) q9[7:4] <= 5; else q9[7:4] <= (e - d);
 reg [7:0] m10 [0:3][0:1];
 always @(posedge g1) if (~a[2]) m10[a[1:0]][a[2]] <= (q9 + {a, e[7:3]});
 always @(posedge clk) if (e[1]) m10[b[1:0]][sel] <= r8;
 reg [7:0] r13; always @(posedge clk) r13 <= m10[b[1:0]][d[0]];
 assign o = {rx2, r7, r8, q9, r13};
endmodule
