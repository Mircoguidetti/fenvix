module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 wire [7:0] y; bb u(.i(d), .o(y)); assign q = y, r = d; endmodule module bb(input [7:0] i, output [7:0] o);
endmodule
