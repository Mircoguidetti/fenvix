//C clk=2
module g6_168(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [36:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg [8:0] q2;
 always @(posedge clk) q2[3:0] <= (e ^ {a, e[8:3]});
 always @(negedge clk or negedge rst_n) if (!rst_n) q2[8:4] <= 5; else q2[8:4] <= d;
 always @(posedge clk) q2[8:4] <= (d - {a, e[8:3]});
 reg [8:0] m3 [0:2];
 always @(posedge v1) m3[2] <= d;
 wire [8:0] r5 = m3[e[1:0]];
 reg [8:0] r6; always @(posedge clk) r6 <= m3[e[1:0]];
 reg [8:0] q7;
 always @(posedge v1) if (~a[2]) q7[4] <= e;
 always @(posedge v1) if ((en | v1)) q7[a[0] +: 2] <= {a, e[8:3]};
 always @(posedge v1) if (~d[0]) q7[2] <= q7[2] + (d & {a, e[8:3]});
 assign o = {v1, q2, r5, r6, q7};
endmodule
