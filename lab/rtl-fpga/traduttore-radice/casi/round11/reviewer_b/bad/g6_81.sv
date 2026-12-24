//C clk=2
module g6_81(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [29:0] o);
 reg g1l; always @* if (!clk) g1l = ~d[0]; wire g1 = clk & g1l;
 reg [5:0] q2;
 always @(posedge clk) q2[2:0] <= (d ^ e);
 always @(negedge clk or negedge rst_n) if (!rst_n) q2[5:3] <= 1; else q2[5:3] <= {a, e[5:3]};
 reg [5:0] q3;
 always @(posedge clk) q3[a[0] +: 2] <= (e ^ d);
 reg [5:0] m4 [0:1];
 always @(posedge g1 or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m4[k] <= k * 3 + 1;  end else begin if (sel) m4[b[1]][2:0] <= (e + e); if (a[2]) m4[b[1]][5:3] <= e; end
 always @(negedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m4[k] <= 0;  end else for (int i6 = 0; i6 < 2; i6++) if (d[i6 % 6]) m4[i6] <= (e ^ d) + i6;
 always @(posedge clk) if (~en) m4[en] <= q3;
 wire [5:0] r8 = m4[en];
 wire [5:0] r9 = m4[a[0]];
 reg [5:0] m10 [0:2];
 always @(posedge clk) begin if ((d[0] & e[1])) m10[(a[1:0] % 3)][2:0] <= (d & r8); if ((sel ^ a[2])) m10[(a[1:0] % 3)][5:3] <= (q2 ^ r9); end
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 3; k++) m10[k] <= k;  end else for (int i12 = 0; i12 < 3; i12++) if (e[i12 % 6]) m10[i12] <= e + i12;
 reg [5:0] r13; always @(posedge g1) r13 <= m10[0];
 assign o = {q2, q3, r8, r9, r13};
endmodule
