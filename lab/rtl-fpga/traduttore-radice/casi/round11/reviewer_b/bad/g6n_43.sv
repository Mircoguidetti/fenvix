//C clk=2,clk2=4@1
module g6n_43(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [12:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg [5:0] q2;
 always @(posedge clk2 or negedge rst_n) if (!rst_n) q2 <= 1; else if (en) q2 <= q2 + e;
 always @(posedge v1 or negedge rst_n) if (!rst_n) q2 <= 0; else if (sel) q2 <= q2 + {a, e[5:3]};
 always @(posedge v1) if (sel) q2 <= q2 + (d & e);
 reg [5:0] m3 [0:3];
 always @(posedge clk) for (int i4 = 0; i4 < 4; i4++) if (d[i4 % 6]) m3[i4] <= d + i4;
 always @(posedge clk2) if (d[0]) m3[e[1:0]] <= e;
 always @(posedge clk2) begin if ((en ^ a[2])) m3[e[1:0]] <= d; if (~a[2]) m3[a[1:0]] <= (e ^ q2); end
 wire [5:0] r7 = m3[a[1:0]];
 assign o = {v1, q2, r7};
endmodule
