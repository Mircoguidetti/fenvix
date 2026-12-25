module sn_partial_comb(input clk, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:1]; always_comb begin x[0] = a; y = x[0] + x[1]; end always_comb x[1] = b + 1;
endmodule
