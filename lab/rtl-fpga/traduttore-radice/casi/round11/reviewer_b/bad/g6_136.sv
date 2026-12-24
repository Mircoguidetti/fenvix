//C clk=2,clk2=4
module g6_136(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [57:0] o);
 reg g1l; always @* if (!clk) g1l = e[1]; wire g1 = clk & g1l;
 reg v2 = 0; always @(posedge clk) v2 <= ~v2;
 reg rx3; always @(posedge clk or negedge rst_n) if (!rst_n) rx3 <= 0; else rx3 <= 1;
 reg [7:0] m4 [0:4];
 always @(negedge clk) begin if (e[1]) m4[(b[2:0] % 5)] <= {a, e[7:3]}; if (~sel) m4[(a[2:0] % 5)] <= (e - {a, e[7:3]}); end
 always @(posedge g1 iff en) if ((d[0] | sel)) m4[(b[2:0] % 5)] <= (e - {a, e[7:3]});
 always @(posedge v2 iff rx3) begin if (rx3) m4[e[2:0]] <= e; if (~a[2]) m4[(b[2:0] % 5)] <= e; end
 reg [7:0] r8; always @(posedge clk) r8 <= m4[(e[2:0] % 5)];
 wire [7:0] r9 = m4[1];
 reg [7:0] m10 [0:1];
 always @(posedge g1 or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m10[k] <= k;  end else begin if ((v2 ^ sel)) m10[a[0]][3:0] <= r9; if (sel) m10[a[0]][7:4] <= (r9 + r8); end
 always @(posedge g1) begin if ((en ^ a[2])) m10[en] <= d; if (rx3) m10[en] <= e; end
 wire [7:0] r13 = m10[en];
 reg [7:0] r14; always @(posedge clk2) r14 <= m10[a[0]];
 reg [7:0] m15 [0:3][0:1];
 always @(negedge clk) if (v2) m15[b[1:0]][a[2]] <= ({a, e[7:3]} - r9);
 wire [7:0] r17 = m15[a[1:0]][v2];
 wire [7:0] r18 = m15[b[1:0]][e[1]];
 reg [7:0] q19;
 always @(negedge clk) if (sel) q19 <= q19 + (r13 & d);
 assign o = {v2, rx3, r8, r9, r13, r14, r17, r18, q19};
endmodule
