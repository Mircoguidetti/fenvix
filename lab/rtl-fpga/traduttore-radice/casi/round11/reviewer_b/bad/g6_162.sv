//C clk=2,clk2=6@2
module g6_162(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [7:0] o);
 reg g1l; always @* if (!clk) g1l = ~sel; wire g1 = clk & g1l;
 reg [3:0] m2 [0:4];
 always @(negedge clk) begin if (en) m2[3][1:0] <= e; if (~d[0]) m2[3][3:2] <= (e ^ {a, e[3:3]}); end
 always @(negedge clk iff e[1]) for (int i4 = 0; i4 < 5; i4++) if (e[i4 % 4]) m2[i4] <= d + i4;
 wire [3:0] r5 = m2[(e[2:0] % 5)];
 reg [3:0] q6;
 always @(posedge g1 iff en) if ((d[0] ^ a[2])) q6 <= q6 + r5;
 assign o = {r5, q6};
endmodule
