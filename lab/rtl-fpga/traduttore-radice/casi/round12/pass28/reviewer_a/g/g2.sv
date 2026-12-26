//C clk=2
module sub #(parameter W = 8, S = 0)(input [15:0] a, output [15:0] y); wire [W-1:0] v = a; if (S + 6 <= W) begin assign y = v[S +: 6]; end else begin assign y = v[W-1:S]; end endmodule
module g2(input clk, input [15:0] a, output [15:0] y, z, w);
 sub #(8, 0) s0(a, y); sub #(8, 4) s1(a, z); sub #(12, 4) s2(a, w);
endmodule
