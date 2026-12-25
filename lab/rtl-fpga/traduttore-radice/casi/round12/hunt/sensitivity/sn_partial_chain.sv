module sn_partial_chain(input clk, input [7:0] a, output logic [7:0] y);
  logic [7:0] x [0:4]; always @* begin x[0] = a; x[2] = x[1] + 1; x[4] = x[3] + 1; end always @* begin x[1] = x[0] ^ 5; x[3] = x[2] ^ 9; end assign y = x[4];
endmodule
