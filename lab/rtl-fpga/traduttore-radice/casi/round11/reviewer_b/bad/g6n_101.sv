//C clk=2
module g6n_101(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [29:0] o);
 reg [5:0] q1;
 always @(negedge clk) q1 <= q1 + (e ^ {a, e[5:3]});
 reg [5:0] q2;
 always @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 3; else q2 <= q2 + ({a, e[5:3]} - e);
 reg [5:0] m3 [0:1];
 always @(posedge clk) for (int i4 = 0; i4 < 3; i4++) if (e[i4]) m3[a[0]][2*i4 +: 2] <= q1 >> i4;
 always @(posedge clk) for (int i5 = 0; i5 < 2; i5++) if (e[i5 % 6]) m3[i5] <= {a, e[5:3]} + i5;
 reg [5:0] r6; always @(posedge clk) r6 <= m3[en];
 reg [5:0] r7; always @(negedge clk) r7 <= m3[b[1]];
 reg [5:0] q8;
 always @(posedge clk) if (~d[0]) q8[2:0] <= q8[2:0] + (d + r6);
 always @(posedge clk or negedge rst_n) if (!rst_n) q8[5:3] <= 5; else if (en) q8[5:3] <= (q2 ^ q1);
 always @(posedge clk or negedge rst_n) if (!rst_n) q8[5:3] <= 0; else q8[5:3] <= (e - q1);
 assign o = {q1, q2, r6, r7, q8};
endmodule
