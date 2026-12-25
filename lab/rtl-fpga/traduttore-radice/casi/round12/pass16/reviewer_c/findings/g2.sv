module g2(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 struct packed {logic [7:0] x, y;} s; always_comb begin s.x = d; o = s.y; s.y = a[7:0]; end
endmodule
