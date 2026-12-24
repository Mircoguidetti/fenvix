//C clk=2,clk2=6@2
module g6_119(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [27:0] o);
 reg rx1; always @(posedge clk or negedge rst_n) if (!rst_n) rx1 <= 0; else rx1 <= 1;
 reg [8:0] m2 [0:4];
 always @(posedge clk2) if (~a[2]) m2[d[2:0]] <= ({a, e[8:3]} ^ e);
 reg [8:0] r4; always @(posedge clk2) r4 <= m2[4];
 reg [8:0] r5; always @* if (!clk) r5 = m2[2];
 reg [8:0] m6 [0:2];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 3; k++) m6[k] <= 0;  end else if (e[1]) m6[(d[1:0] % 3)] <= (e ^ e);
 always @(posedge clk2) for (int i8 = 0; i8 < 4; i8++) if (d[i8]) m6[e[1:0]][2*i8 +: 2] <= r5 >> i8;
 reg [8:0] r9; always @(posedge clk) r9 <= m6[1];
 assign o = {rx1, r4, r5, r9};
endmodule
