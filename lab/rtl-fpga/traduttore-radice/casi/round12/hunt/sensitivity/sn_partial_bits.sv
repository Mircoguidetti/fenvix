module sn_partial_bits(input clk, input [7:0] a, b, output logic [7:0] y);
  logic [15:0] x; always @* begin x[7:0] = a; y = x[7:0] + x[15:8]; end always @* x[15:8] = b ^ 3;
endmodule
