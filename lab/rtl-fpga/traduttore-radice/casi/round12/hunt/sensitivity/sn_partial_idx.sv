module sn_partial_idx(input clk, input [1:0] i, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:3], z; always @* begin x[0] = a; x[1] = a + 1; y = x[i] + z; end always @* begin x[2] = b; x[3] = z; end always @* z = b ^ a;
endmodule
