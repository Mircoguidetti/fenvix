//C clk=2
module g6_117(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [6:0] o);
 reg rx1; always @(posedge clk or negedge rst_n) if (!rst_n) rx1 <= 0; else rx1 <= 1;
 reg [5:0] m2 [0:1][0:1];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m2[k][0] <= k * 3 + 1; for (int k = 0; k < 2; k++) m2[k][1] <= 0; end else m2[b[1]][rx1] <= d;
 always @(posedge clk) m2[a[0]][d[0]] <= e;
 reg [5:0] r5; always @(posedge clk) r5 <= m2[a[0]][rx1];
 assign o = {rx1, r5};
endmodule
