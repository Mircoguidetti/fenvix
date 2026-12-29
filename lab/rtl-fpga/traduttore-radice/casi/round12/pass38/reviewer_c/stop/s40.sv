 module s40(input logic clk, rst_n, input logic [3:0] c, input logic [7:0] a, b, output logic [7:0] q); wire [7:0] w; and u0[7:0](w, a, b); xor u1[7:0](q, w, {8{c[0]}}); endmodule
