//C clk=2,clk2=2
module g6_14(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [17:0] o);
 reg [8:0] q1;
 always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 3; else q1 <= q1 + {a, e[8:3]};
 reg [8:0] m2 [0:7];
 always @(posedge clk) for (int i3 = 0; i3 < 4; i3++) if (d[i3]) m2[e[2:0]][2*i3 +: 2] <= (d & q1) >> i3;
 always @(posedge clk) if (sel) m2[e[2:0]] <= {a, e[8:3]};
 always @(posedge clk) if ((sel & sel)) m2[e[2:0]] <= {a, e[8:3]};
 reg [8:0] r6; always @(posedge clk) r6 <= m2[a[2:0]];
 assign o = {q1, r6};
endmodule
