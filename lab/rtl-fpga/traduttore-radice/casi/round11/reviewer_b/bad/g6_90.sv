//C clk=2,clk2=6@2
module g6_90(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [29:0] o);
 reg [5:0] m1 [0:1];
 always @(posedge clk2) if (sel) m1[a[0]] <= {a, e[5:3]};
 always @(posedge clk) for (int i3 = 0; i3 < 3; i3++) if (e[i3]) m1[a[0]][2*i3 +: 2] <= (d - {a, e[5:3]}) >> i3;
 reg [5:0] r4; always @(posedge clk) r4 <= m1[a[0]];
 reg [5:0] r5; always @(posedge clk) r5 <= m1[a[0]];
 reg [5:0] m6 [0:4];
 always @(posedge clk) begin if (sel) m6[d[2:0]][2:0] <= ({a, e[5:3]} & {a, e[5:3]}); if (a[2]) m6[d[2:0]][5:3] <= r4; end
 always @(posedge clk) if (a[2]) m6[b[2:0]] <= (e & r4);
 wire [5:0] r9 = m6[2];
 reg [5:0] r10; always @(posedge clk) r10 <= m6[2];
 reg [5:0] q11;
 always @(posedge clk or negedge rst_n) if (!rst_n) q11[2:0] <= 1; else q11[2:0] <= r5;
 always @(posedge clk) q11[5:3] <= r4;
 assign o = {r4, r5, r9, r10, q11};
endmodule
