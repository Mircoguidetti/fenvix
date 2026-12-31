module t(input clk, input [7:0] a, output logic [7:0] y);
 bit [7:0] b; byte unsigned c; always_comb begin b = a; c = b + 1; y = c++; end
endmodule
