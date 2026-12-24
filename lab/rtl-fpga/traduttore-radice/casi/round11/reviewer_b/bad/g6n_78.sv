//C clk=2
module g6n_78(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [41:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg rx2; always @(posedge clk or negedge rst_n) if (!rst_n) rx2 <= 0; else rx2 <= 1;
 reg [7:0] q3;
 always @(posedge clk) if (en) q3[7] <= q3[7] + (e + {a, e[7:3]});
 always @(posedge clk) if (a[2]) q3 <= q3 + {a, e[7:3]};
 reg [7:0] q4;
 always @(posedge clk) if ((v1 | d[0])) q4[3:0] <= q3;
 always @(posedge v1 or negedge rst_n) if (!rst_n) q4[7:4] <= 0; else if (en) q4[7:4] <= d;
 reg [7:0] m5 [0:1];
 always @(posedge clk) if (rx2) m5[b[1]] <= e;
 always @(posedge v1) if ((v1 | a[2])) m5[en] <= d;
 always @(posedge clk) for (int i8 = 0; i8 < 2; i8++) if (e[i8 % 8]) m5[i8] <= e + i8;
 reg [7:0] r9; always @* if (!clk) r9 = m5[a[0]];
 reg [7:0] m10 [0:7][0:1];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m10[k][0] <= 0; for (int k = 0; k < 8; k++) m10[k][1] <= 0; end else if (en) m10[e[2:0]][sel] <= q4;
 always @(posedge v1) if ((a[2] & v1)) m10[d[2:0]][sel] <= d;
 always @(posedge v1 or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m10[k][0] <= k * 3 + 1; for (int k = 0; k < 8; k++) m10[k][1] <= 0; end else if ((a[2] ^ a[2])) m10[e[2:0]][rx2] <= q3;
 reg [7:0] r14; always @* if (!clk) r14 = m10[a[2:0]][rx2];
 wire [7:0] r15 = m10[d[2:0]][en];
 assign o = {v1, rx2, q3, q4, r9, r14, r15};
endmodule
