module ko_div_zero_num(input clk, input [31:0] c, output logic [31:0] q, r, output logic z); logic [31:0] b; always_comb begin b = 0; q = c / b; r = c % b; z = c / b == c % b; end endmodule
