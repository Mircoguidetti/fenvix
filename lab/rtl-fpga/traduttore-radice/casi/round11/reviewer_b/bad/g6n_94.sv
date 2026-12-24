//C clk=2
module g6n_94(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [20:0] o);
 reg rx1; always @(posedge clk or negedge rst_n) if (!rst_n) rx1 <= 0; else rx1 <= 1;
 reg [3:0] q2;
 always @(posedge clk or negedge rst_n) if (!rst_n) q2[1:0] <= 0; else if (a[2]) q2[1:0] <= q2[1:0] + ({a, e[3:3]} - {a, e[3:3]});
 always @(negedge clk) if (en) q2[3:2] <= q2[3:2] + d;
 always @(posedge clk or negedge rst_n) if (!rst_n) q2[3:2] <= 5; else if (sel) q2[3:2] <= q2[3:2] + d;
 reg [3:0] m3 [0:3];
 always @(posedge clk) begin if ((sel & rx1)) m3[b[1:0]][1:0] <= e; if ((sel | en)) m3[b[1:0]][3:2] <= {a, e[3:3]}; end
 always @(posedge clk) for (int i5 = 0; i5 < 2; i5++) if (d[i5]) m3[d[1:0]][2*i5 +: 2] <= (q2 & q2) >> i5;
 wire [3:0] r6 = m3[d[1:0]];
 wire [3:0] r7 = m3[b[1:0]];
 reg [3:0] q8;
 always @(negedge clk or negedge rst_n) if (!rst_n) q8[3] <= 5; else if (d[0]) q8[3] <= d;
 always @(posedge clk) if (sel) q8 <= (r6 + {a, e[3:3]});
 reg [3:0] q9;
 always @(posedge clk) q9[1:0] <= r6;
 always @(posedge clk) q9[3:2] <= q9[3:2] + q2;
 assign o = {rx1, q2, r6, r7, q8, q9};
endmodule
