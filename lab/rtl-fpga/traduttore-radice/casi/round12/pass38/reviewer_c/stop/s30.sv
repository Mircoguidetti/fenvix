 module s30(input logic clk, rst_n, input logic [3:0] c, input logic [7:0] a, b, output logic [7:0] q); logic [7:0] x, y; always_comb begin x = a; y = x; x = b; q = x ^ y; end endmodule
