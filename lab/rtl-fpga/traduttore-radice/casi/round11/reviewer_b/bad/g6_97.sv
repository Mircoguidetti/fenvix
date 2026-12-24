//C clk=2
module g6_97(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [39:0] o);
 reg [7:0] q1;
 always @(negedge clk iff en) q1[3:0] <= q1[3:0] + {a, e[7:3]};
 always @(posedge clk) q1[7:4] <= {a, e[7:3]};
 reg [7:0] m2 [0:1];
 always @(posedge clk) for (int i3 = 0; i3 < 2; i3++) if (d[i3 % 8]) m2[i3] <= (e & q1) + i3;
 wire [7:0] r4 = m2[b[1]];
 reg [7:0] r5; always @(posedge clk iff e[1]) r5 <= m2[b[1]];
 reg [7:0] q6;
 always @(posedge clk) q6 <= q6 + r4;
 reg [7:0] m7 [0:3];
 always @(posedge clk iff a[2]) for (int i8 = 0; i8 < 4; i8++) if (d[i8]) m7[e[1:0]][2*i8 +: 2] <= (e & e) >> i8;
 always @(posedge clk iff (en & en)) m7[e[1:0]] <= (r5 ^ q1);
 reg [7:0] r10; always @(posedge clk) r10 <= m7[b[1:0]];
 assign o = {q1, r4, r5, q6, r10};
endmodule
