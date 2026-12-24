//C clk=2,clk2=4@1
module g6n_96(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [35:0] o);
 reg [8:0] m1 [0:1];
 always @(posedge clk2) if ((sel & en)) m1[b[1]] <= d;
 always @(negedge clk) if (d[0]) m1[b[1]] <= e;
 always @(posedge clk) for (int i4 = 0; i4 < 4; i4++) if (d[i4]) m1[b[1]][2*i4 +: 2] <= (d & {a, e[8:3]}) >> i4;
 reg [8:0] r5; always @(posedge clk2) r5 <= m1[a[0]];
 wire [8:0] r6 = m1[en];
 reg [8:0] m7 [0:2];
 always @(negedge clk) begin if (e[1]) m7[(e[1:0] % 3)] <= r5; if (d[0]) m7[0] <= r5; end
 always @(posedge clk2) if (d[0]) m7[(b[1:0] % 3)] <= r5;
 reg [8:0] r10; always @(negedge clk) r10 <= m7[a[1:0]];
 reg [8:0] m11 [0:3];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m11[k] <= k * 3 + 1;  end else if (sel) m11[b[1:0]] <= e;
 always @(posedge clk2) if (~sel) m11[d[1:0]] <= (r10 ^ r6);
 always @(posedge clk2) if (~sel) m11[e[1:0]] <= r5;
 reg [8:0] r15; always @(posedge clk2) r15 <= m11[b[1:0]];
 assign o = {r5, r6, r10, r15};
endmodule
