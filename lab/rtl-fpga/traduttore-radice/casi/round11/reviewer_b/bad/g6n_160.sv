//C clk=2
module g6n_160(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [36:0] o);
 reg g1l; always @* if (!clk) g1l = d[0]; wire g1 = clk & g1l;
 reg v2 = 0; always @(posedge clk) v2 <= ~v2;
 reg [8:0] q3;
 always @(posedge g1) q3[3:0] <= (e & e);
 always @(posedge g1) q3[8:4] <= d;
 reg [8:0] q4;
 always @(posedge clk or negedge rst_n) if (!rst_n) q4[3:0] <= 1; else q4[3:0] <= q4[3:0] + (e ^ {a, e[8:3]});
 always @(posedge clk or negedge rst_n) if (!rst_n) q4[8:4] <= 5; else if (d[0]) q4[8:4] <= {a, e[8:3]};
 reg [8:0] m5 [0:3];
 always @(posedge v2) for (int i6 = 0; i6 < 4; i6++) if (e[i6 % 9]) m5[i6] <= d + i6;
 always @(negedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m5[k] <= k * 3 + 1;  end else if (a[2]) m5[d[1:0]] <= q4;
 reg [8:0] r8; always @(posedge g1) r8 <= m5[e[1:0]];
 reg [8:0] m9 [0:1];
 always @(posedge clk) begin if (a[2]) m9[en][3:0] <= (q4 - q3); if (e[1]) m9[en][8:4] <= d; end
 always @(posedge clk) for (int i11 = 0; i11 < 4; i11++) if (e[i11]) m9[en][2*i11 +: 2] <= q3 >> i11;
 always @(negedge clk) begin if (en) m9[b[1]][3:0] <= q3; if ((v2 | a[2])) m9[b[1]][8:4] <= (e & q3); end
 wire [8:0] r13 = m9[b[1]];
 assign o = {v2, q3, q4, r8, r13};
endmodule
