//C clk=2,clk2=6@2
module g6_13(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [32:0] o);
 reg rx1; always @(posedge clk or negedge rst_n) if (!rst_n) rx1 <= 0; else rx1 <= 1;
 reg [7:0] q2;
 always @(posedge clk2) if (d[0]) q2 <= q2 + ({a, e[7:3]} + {a, e[7:3]});
 always @(posedge clk or negedge rst_n) if (!rst_n) q2[5] <= 1; else if (~e[1]) q2[5] <= (d - e);
 always @(negedge clk) if (a[2]) q2[a[0] +: 2] <= q2 + (e ^ d);
 reg [7:0] m3 [0:1];
 always @(posedge clk2) if (sel) m3[b[1]] <= {a, e[7:3]};
 wire [7:0] r5 = m3[a[0]];
 reg [7:0] m6 [0:3][0:1];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m6[k][0] <= k; for (int k = 0; k < 4; k++) m6[k][1] <= 0; end else begin if (rx1) m6[d[1:0]][sel][3:0] <= e; if (rx1) m6[d[1:0]][sel][7:4] <= d; end
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m6[k][0] <= k * 3 + 1; for (int k = 0; k < 4; k++) m6[k][1] <= 0; end else if (~rx1) m6[a[1:0]][a[2]] <= {a, e[7:3]};
 reg [7:0] r9; always @(posedge clk2) r9 <= m6[e[1:0]][a[2]];
 reg [7:0] r10; always @(posedge clk) r10 <= m6[a[1:0]][sel];
 assign o = {rx1, q2, r5, r9, r10};
endmodule
