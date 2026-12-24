//C clk=2,clk2=2
module g6n_126(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [42:0] o);
 reg g1l; always @* if (!clk) g1l = sel; wire g1 = clk & g1l;
 reg v2 = 0; always @(posedge clk) v2 <= ~v2;
 reg [5:0] q3;
 always @(posedge clk2) if (a[2]) q3[1] <= (d & {a, e[5:3]});
 always @(posedge v2) if (~e[1]) q3[3] <= {a, e[5:3]};
 always @(posedge g1) if (~v2) q3 <= q3 + (e + e);
 reg [5:0] m4 [0:1];
 always @(posedge g1) begin if (~sel) m4[en] <= q3; if (~v2) m4[a[0]] <= e; end
 always @(posedge clk) m4[a[0]] <= e;
 reg [5:0] r7; always @(posedge clk) r7 <= m4[en];
 reg [5:0] r8; always @(posedge v2) r8 <= m4[en];
 reg [5:0] m9 [0:1];
 always @(posedge g1) if (~a[2]) m9[a[0]] <= q3;
 always @(posedge g1) for (int i11 = 0; i11 < 3; i11++) if (d[i11]) m9[a[0]][2*i11 +: 2] <= (q3 + e) >> i11;
 reg [5:0] r12; always @(posedge clk) r12 <= m9[b[1]];
 reg [5:0] r13; always @(posedge g1) r13 <= m9[en];
 reg [5:0] m14 [0:3];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m14[k] <= 0;  end else for (int i15 = 0; i15 < 4; i15++) if (d[i15 % 6]) m14[i15] <= r12 + i15;
 reg [5:0] r16; always @(posedge clk) r16 <= m14[e[1:0]];
 reg [5:0] r17; always @* if (!clk) r17 = m14[a[1:0]];
 assign o = {v2, q3, r7, r8, r12, r13, r16, r17};
endmodule
