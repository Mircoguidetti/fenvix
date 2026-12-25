module t(input clk, input [63:0] a, b, input uns, br, input [7:0] d, output logic [7:0] y); wire [64:0] s = {1'b0,a} - {1'b0,b}; always_comb begin y = d; if (br & (s[64] ^ uns)) y = 0; end endmodule
