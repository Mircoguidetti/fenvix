//C clk=2,clk2=10@3
module g6n_83(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [15:0] o);
 reg [7:0] m1 [0:4];
 always @(posedge clk) begin if (~en) m1[(d[2:0] % 5)] <= d; if (e[1]) m1[e[2:0]] <= d; end
 always @(posedge clk) for (int i3 = 0; i3 < 5; i3++) if (d[i3 % 8]) m1[i3] <= ({a, e[7:3]} + d) + i3;
 reg [7:0] r4; always @* if (!clk) r4 = m1[d[2:0]];
 wire [7:0] r5 = m1[d[2:0]];
 assign o = {r4, r5};
endmodule
