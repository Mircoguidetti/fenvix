//C clk=2,clk2=10@3
module g6_33(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [8:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg [3:0] m2 [0:7];
 always @(posedge clk) m2[e[2:0]] <= d;
 reg [3:0] r4; always @(posedge clk) r4 <= m2[e[2:0]];
 reg [3:0] m5 [0:2][0:1];
 always @(posedge clk iff en) if ((en & d[0])) m5[2][en] <= e;
 always @(negedge clk iff sel) if (v1) m5[(e[1:0] % 3)][sel] <= {a, e[3:3]};
 wire [3:0] r8 = m5[a[1:0]][a[2]];
 assign o = {v1, r4, r8};
endmodule
