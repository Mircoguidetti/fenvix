module x05(input logic clk, input logic [1:0] s, input logic [7:0] a [4], b[4], output logic [7:0] y [4]); always_comb begin y = s[0] ? a : b; if (s[1]) y[1:2] = b[2:3]; end
endmodule
