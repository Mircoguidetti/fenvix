//C clk=2,clk2=4
module g6n_104(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [30:0] o);
 reg g1l; always @* if (!clk) g1l = (d[0] ^ sel); wire g1 = clk & g1l;
 reg rx2; always @(posedge clk or negedge rst_n) if (!rst_n) rx2 <= 0; else rx2 <= 1;
 reg [5:0] q3;
 always @(posedge clk) if (e[1]) q3[2:0] <= (e & {a, e[5:3]});
 always @(posedge clk) q3[5:3] <= ({a, e[5:3]} - {a, e[5:3]});
 always @(posedge clk) if (e[1]) q3[5:3] <= (e & e);
 reg [5:0] m4 [0:2][0:1];
 always @(posedge clk) for (int i5 = 0; i5 < 3; i5++) if (d[i5]) m4[2][a[2]][2*i5 +: 2] <= q3 >> i5;
 reg [5:0] r6; always @(posedge g1) r6 <= m4[(a[1:0] % 3)][d[0]];
 reg [5:0] r7; always @* if (!clk) r7 = m4[b[1:0]][a[2]];
 reg [5:0] m8 [0:7];
 always @(posedge clk2) if (rx2) m8[e[2:0]] <= r6;
 always @(posedge clk2 or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m8[k] <= k;  end else if (en) m8[d[2:0]] <= {a, e[5:3]};
 wire [5:0] r11 = m8[b[2:0]];
 reg [5:0] q12;
 always @(posedge clk) if ((e[1] & e[1])) q12[2:0] <= q12[2:0] + r11;
 always @(posedge g1) q12[5:3] <= q3;
 assign o = {rx2, q3, r6, r7, r11, q12};
endmodule
