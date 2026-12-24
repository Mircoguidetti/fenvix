//C clk=2,clk2=4
module g6_132(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [12:0] o);
 reg rx1; always @(posedge clk or negedge rst_n) if (!rst_n) rx1 <= 0; else rx1 <= 1;
 reg [3:0] m2 [0:3][0:1];
 always @(posedge clk) for (int i3 = 0; i3 < 2; i3++) if (d[i3]) m2[a[1:0]][e[1]][2*i3 +: 2] <= {a, e[3:3]} >> i3;
 always @(posedge clk2) if (sel) m2[a[1:0]][a[2]] <= d;
 wire [3:0] r5 = m2[d[1:0]][a[2]];
 reg [3:0] q6;
 always @(negedge clk or negedge rst_n) if (!rst_n) q6[1:0] <= 0; else q6[1:0] <= q6[1:0] + {a, e[3:3]};
 always @(posedge clk or negedge rst_n) if (!rst_n) q6[3:2] <= 3; else q6[3:2] <= (e - {a, e[3:3]});
 always @(posedge clk or negedge rst_n) if (!rst_n) q6[3:2] <= 0; else q6[3:2] <= q6[3:2] + d;
 reg [3:0] m7 [0:4];
 always @(posedge clk2) begin if (sel) m7[(d[2:0] % 5)] <= ({a, e[3:3]} - {a, e[3:3]}); if (~e[1]) m7[0] <= q6; end
 reg [3:0] r9; always @* if (!clk) r9 = m7[(d[2:0] % 5)];
 assign o = {rx1, r5, q6, r9};
endmodule
