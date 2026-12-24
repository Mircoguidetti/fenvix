//C clk=2
module g6n_133(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [25:0] o);
 reg g1l; always @* if (!clk) g1l = e[1]; wire g1 = clk & g1l;
 reg v2 = 0; always @(posedge clk) v2 <= ~v2;
 reg rx3; always @(posedge clk or negedge rst_n) if (!rst_n) rx3 <= 0; else rx3 <= 1;
 reg [3:0] m4 [0:2];
 always @(posedge v2) begin if (~d[0]) m4[(a[1:0] % 3)][1:0] <= (d - e); if (a[2]) m4[(a[1:0] % 3)][3:2] <= d; end
 always @(posedge v2) m4[d[1:0]] <= e;
 always @(negedge clk) for (int i7 = 0; i7 < 2; i7++) if (d[i7]) m4[b[1:0]][2*i7 +: 2] <= d >> i7;
 wire [3:0] r8 = m4[b[1:0]];
 wire [3:0] r9 = m4[0];
 reg [3:0] m10 [0:4];
 always @(posedge clk) m10[2] <= e;
 always @(posedge g1 or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 5; k++) m10[k] <= k;  end else m10[a[2:0]] <= (r9 ^ r8);
 always @(posedge g1) m10[(e[2:0] % 5)] <= r8;
 reg [3:0] r14; always @(negedge clk) r14 <= m10[(a[2:0] % 5)];
 reg [3:0] m15 [0:3];
 always @(posedge clk) if (~e[1]) m15[d[1:0]] <= r9;
 always @(posedge clk) begin if (~sel) m15[a[1:0]] <= (r8 - r9); if ((rx3 ^ sel)) m15[a[1:0]] <= {a, e[3:3]}; end
 reg [3:0] r18; always @(posedge g1) r18 <= m15[b[1:0]];
 reg [3:0] r19; always @* if (!clk) r19 = m15[d[1:0]];
 reg [3:0] q20;
 always @(negedge clk) q20[1:0] <= e;
 always @(posedge g1) q20[3:2] <= ({a, e[3:3]} - r8);
 assign o = {v2, rx3, r8, r9, r14, r18, r19, q20};
endmodule
