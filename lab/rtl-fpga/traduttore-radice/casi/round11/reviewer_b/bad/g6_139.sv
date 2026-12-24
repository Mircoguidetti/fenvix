//C clk=2,clk2=2
module g6_139(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [44:0] o);
 reg [8:0] m1 [0:2];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 3; k++) m1[k] <= 0;  end else m1[(e[1:0] % 3)] <= e;
 always @(posedge clk) begin if (sel) m1[(d[1:0] % 3)][3:0] <= e; if (d[0]) m1[(d[1:0] % 3)][8:4] <= ({a, e[8:3]} ^ d); end
 always @(posedge clk2) for (int i4 = 0; i4 < 3; i4++) if (d[i4 % 9]) m1[i4] <= e + i4;
 reg [8:0] r5; always @(posedge clk2) r5 <= m1[(d[1:0] % 3)];
 reg [8:0] r6; always @* if (!clk) r6 = m1[1];
 reg [8:0] m7 [0:4];
 always @(posedge clk) if (sel) m7[e[2:0]] <= {a, e[8:3]};
 always @(negedge clk) for (int i9 = 0; i9 < 4; i9++) if (e[i9]) m7[(e[2:0] % 5)][2*i9 +: 2] <= r6 >> i9;
 always @(posedge clk) begin if ((a[2] & sel)) m7[(d[2:0] % 5)][3:0] <= r5; if (a[2]) m7[(d[2:0] % 5)][8:4] <= d; end
 wire [8:0] r11 = m7[(e[2:0] % 5)];
 reg [8:0] q12;
 always @(posedge clk or negedge rst_n) if (!rst_n) q12 <= 3; else q12 <= ({a, e[8:3]} & r6);
 reg [8:0] m13 [0:1][0:1];
 always @(posedge clk) begin if (a[2]) m13[a[0]][d[0]] <= q12; if (sel) m13[b[1]][en] <= e; end
 always @(posedge clk) if (en) m13[en][en] <= r5;
 wire [8:0] r16 = m13[en][a[2]];
 assign o = {r5, r6, r11, q12, r16};
endmodule
