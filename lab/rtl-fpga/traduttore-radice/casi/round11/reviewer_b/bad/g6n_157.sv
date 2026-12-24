//C clk=2,clk2=4
module g6n_157(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [9:0] o);
 reg rx1; always @(posedge clk or negedge rst_n) if (!rst_n) rx1 <= 0; else rx1 <= 1;
 reg [8:0] m2 [0:1];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m2[k] <= 0;  end else if ((d[0] & rx1)) m2[en] <= e;
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m2[k] <= 0;  end else if (~d[0]) m2[en] <= d;
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m2[k] <= k * 3 + 1;  end else begin if (d[0]) m2[a[0]][3:0] <= (d - d); if (a[2]) m2[a[0]][8:4] <= ({a, e[8:3]} ^ e); end
 reg [8:0] r6; always @(posedge clk) r6 <= m2[en];
 assign o = {rx1, r6};
endmodule
