//C clk=2
module g6_163(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [24:0] o);
 reg g1l; always @* if (!clk) g1l = (en ^ e[1]); wire g1 = clk & g1l;
 reg rx2; always @(posedge clk or negedge rst_n) if (!rst_n) rx2 <= 0; else rx2 <= 1;
 reg [5:0] q3;
 always @(posedge clk) q3 <= e;
 reg [5:0] m4 [0:3];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m4[k] <= 0;  end else begin if (~sel) m4[b[1:0]][2:0] <= (q3 & d); if (~e[1]) m4[b[1:0]][5:3] <= e; end
 always @(posedge clk) if (d[0]) m4[b[1:0]] <= d;
 always @(posedge clk) for (int i7 = 0; i7 < 3; i7++) if (e[i7]) m4[b[1:0]][2*i7 +: 2] <= (d - d) >> i7;
 reg [5:0] r8; always @(posedge clk) r8 <= m4[d[1:0]];
 reg [5:0] m9 [0:4];
 always @(posedge clk) begin if ((a[2] & d[0])) m9[(a[2:0] % 5)][2:0] <= e; if (sel) m9[(a[2:0] % 5)][5:3] <= (r8 - q3); end
 always @(posedge clk) m9[b[2:0]] <= d;
 wire [5:0] r12 = m9[(d[2:0] % 5)];
 reg [5:0] r13; always @* if (!clk) r13 = m9[4];
 assign o = {rx2, q3, r8, r12, r13};
endmodule
