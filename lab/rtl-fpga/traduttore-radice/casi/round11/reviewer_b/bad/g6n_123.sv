//C clk=2
module g6n_123(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [12:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg [3:0] q2;
 always @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 0; else if ((d[0] | e[1])) q2 <= {a, e[3:3]};
 always @(posedge v1) if (~v1) q2 <= q2 + (e - d);
 reg [3:0] m3 [0:1];
 always @(posedge clk) begin if (a[2]) m3[a[0]][1:0] <= e; if (en) m3[a[0]][3:2] <= e; end
 always @(posedge clk) for (int i5 = 0; i5 < 2; i5++) if (e[i5]) m3[en][2*i5 +: 2] <= d >> i5;
 always @(posedge clk) m3[b[1]] <= ({a, e[3:3]} & {a, e[3:3]});
 wire [3:0] r7 = m3[en];
 reg [3:0] q8;
 always @(posedge clk or negedge rst_n) if (!rst_n) q8 <= 3; else q8 <= (d ^ r7);
 assign o = {v1, q2, r7, q8};
endmodule
