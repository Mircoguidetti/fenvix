//C clk=2
module g6_174(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [8:0] o);
 reg rx1; always @(posedge clk or negedge rst_n) if (!rst_n) rx1 <= 0; else rx1 <= 1;
 reg [3:0] m2 [0:4][0:1];
 always @(posedge clk) begin if (a[2]) m2[a[2:0]][en][1:0] <= e; if (~rx1) m2[a[2:0]][en][3:2] <= d; end
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 5; k++) m2[k][0] <= k; for (int k = 0; k < 5; k++) m2[k][1] <= 0; end else begin if (~en) m2[(e[2:0] % 5)][a[2]] <= (e + d); if ((rx1 | d[0])) m2[(d[2:0] % 5)][sel] <= {a, e[3:3]}; end
 reg [3:0] r5; always @(posedge clk) r5 <= m2[(e[2:0] % 5)][sel];
 reg [3:0] q6;
 always @(posedge clk) if (a[2]) q6[a[0] +: 2] <= e;
 always @(posedge clk) if (sel) q6[a[0] +: 2] <= {a, e[3:3]};
 always @(posedge clk) if (sel) q6 <= q6 + (d - d);
 assign o = {rx1, r5, q6};
endmodule
