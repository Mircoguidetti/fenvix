`define FF(q, d) always_ff @(posedge clk) q <= d;
`define DIVS(y, a, b, c) assign y = {(a) / (a), (b) / (c)};
module s1(input clk, input [7:0] a, b, c, input [1:0] i, input [1:0][7:0] p, output logic [7:0] q, r, output [15:0] y);
 `FF(q, a) `FF(r, q)
 `DIVS(y, p[i[0]], b, c)
endmodule
