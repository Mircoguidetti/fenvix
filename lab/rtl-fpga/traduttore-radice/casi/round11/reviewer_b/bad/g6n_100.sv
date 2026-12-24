//C clk=2
module g6n_100(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [23:0] o);
 reg [7:0] q1;
 always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 1; else if (en) q1 <= q1 + {a, e[7:3]};
 always @(posedge clk) if (e[1]) q1 <= ({a, e[7:3]} ^ d);
 always @(negedge clk) if (~d[0]) q1 <= d;
 reg [7:0] m2 [0:7][0:1];
 always @(posedge clk) if ((e[1] ^ d[0])) m2[d[2:0]][e[1]] <= d;
 wire [7:0] r4 = m2[e[2:0]][e[1]];
 reg [7:0] m5 [0:1];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m5[k] <= 0;  end else if (a[2]) m5[en] <= d;
 always @(posedge clk) for (int i7 = 0; i7 < 2; i7++) if (d[i7 % 8]) m5[i7] <= ({a, e[7:3]} & r4) + i7;
 reg [7:0] r8; always @(posedge clk) r8 <= m5[a[0]];
 assign o = {q1, r4, r8};
endmodule
