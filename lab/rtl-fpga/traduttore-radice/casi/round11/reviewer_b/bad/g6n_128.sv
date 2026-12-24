//C clk=2
module g6n_128(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [11:0] o);
 reg [5:0] m1 [0:7];
 always @(negedge clk) for (int i2 = 0; i2 < 3; i2++) if (d[i2]) m1[a[2:0]][2*i2 +: 2] <= (d & d) >> i2;
 always @(posedge clk) begin if (a[2]) m1[a[2:0]] <= (e & e); if ((en ^ sel)) m1[a[2:0]] <= {a, e[5:3]}; end
 always @(negedge clk) if (d[0]) m1[d[2:0]] <= {a, e[5:3]};
 reg [5:0] r5; always @(negedge clk) r5 <= m1[e[2:0]];
 reg [5:0] r6; always @* if (!clk) r6 = m1[d[2:0]];
 assign o = {r5, r6};
endmodule
