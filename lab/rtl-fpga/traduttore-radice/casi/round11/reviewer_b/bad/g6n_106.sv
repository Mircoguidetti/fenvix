//C clk=2
module g6n_106(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [16:0] o);
 reg g1l; always @* if (!clk) g1l = (a[2] ^ en); wire g1 = clk & g1l;
 reg v2 = 0; always @(posedge clk) v2 <= ~v2;
 reg [7:0] m3 [0:7];
 always @(posedge clk) begin if (en) m3[e[2:0]][3:0] <= ({a, e[7:3]} & e); if (~a[2]) m3[e[2:0]][7:4] <= {a, e[7:3]}; end
 always @(posedge clk) for (int i5 = 0; i5 < 8; i5++) if (d[i5 % 8]) m3[i5] <= e + i5;
 always @(posedge clk) m3[e[2:0]] <= (d - e);
 wire [7:0] r7 = m3[d[2:0]];
 reg [7:0] r8; always @* if (!clk) r8 = m3[a[2:0]];
 assign o = {v2, r7, r8};
endmodule
