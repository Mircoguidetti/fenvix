//C clk=2
module g6_180(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [19:0] o);
 reg g1l; always @* if (!clk) g1l = a[2]; wire g1 = clk & g1l;
 reg v2 = 0; always @(posedge clk) v2 <= ~v2;
 reg rx3; always @(posedge clk or negedge rst_n) if (!rst_n) rx3 <= 0; else rx3 <= 1;
 reg [5:0] m4 [0:7][0:1];
 always @(posedge g1) if (d[0]) m4[e[2:0]][d[0]] <= d;
 always @(negedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m4[k][0] <= k * 3 + 1; for (int k = 0; k < 8; k++) m4[k][1] <= 0; end else begin if (rx3) m4[e[2:0]][e[1]] <= d; if (d[0]) m4[a[2:0]][e[1]] <= ({a, e[5:3]} - {a, e[5:3]}); end
 reg [5:0] r7; always @(posedge clk) r7 <= m4[b[2:0]][e[1]];
 reg [5:0] q8;
 always @(posedge g1) if (~v2) q8 <= q8 + {a, e[5:3]};
 reg [5:0] m9 [0:7];
 always @(posedge g1) begin if (~d[0]) m9[b[2:0]] <= (q8 ^ {a, e[5:3]}); if ((sel & a[2])) m9[a[2:0]] <= d; end
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m9[k] <= 0;  end else if (~sel) m9[a[2:0]] <= (e ^ e);
 reg [5:0] r12; always @(posedge clk) r12 <= m9[b[2:0]];
 assign o = {v2, rx3, r7, q8, r12};
endmodule
