//C clk=2
module g6_8(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [39:0] o);
 reg [7:0] m1 [0:7];
 always @(posedge clk) if (~sel) m1[b[2:0]] <= {a, e[7:3]};
 always @(negedge clk) for (int i3 = 0; i3 < 4; i3++) if (e[i3]) m1[d[2:0]][2*i3 +: 2] <= e >> i3;
 reg [7:0] r4; always @(posedge clk) r4 <= m1[a[2:0]];
 reg [7:0] q5;
 always @(posedge clk) if (en) q5 <= (d & d);
 always @(negedge clk) if (a[2]) q5 <= e;
 reg [7:0] m6 [0:7];
 always @(posedge clk) for (int i7 = 0; i7 < 4; i7++) if (d[i7]) m6[e[2:0]][2*i7 +: 2] <= q5 >> i7;
 always @(negedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m6[k] <= k;  end else for (int i8 = 0; i8 < 4; i8++) if (e[i8]) m6[d[2:0]][2*i8 +: 2] <= q5 >> i8;
 reg [7:0] r9; always @(posedge clk) r9 <= m6[d[2:0]];
 reg [7:0] r10; always @(posedge clk) r10 <= m6[d[2:0]];
 reg [7:0] m11 [0:1];
 always @(posedge clk) for (int i12 = 0; i12 < 4; i12++) if (d[i12]) m11[b[1]][2*i12 +: 2] <= q5 >> i12;
 always @(posedge clk) m11[a[0]] <= q5;
 wire [7:0] r14 = m11[en];
 assign o = {r4, q5, r9, r10, r14};
endmodule
