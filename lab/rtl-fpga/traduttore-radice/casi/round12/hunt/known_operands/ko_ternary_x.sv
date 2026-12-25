module ko_ternary_x(input clk, input m, input [7:0] a, output logic [7:0] q); logic [3:0] s; always_comb begin s = 4'b1x0z; q = a; if (m) q = s[0] ? 8'h11 : s[3] ? a + 1 : 8'h22; end endmodule
