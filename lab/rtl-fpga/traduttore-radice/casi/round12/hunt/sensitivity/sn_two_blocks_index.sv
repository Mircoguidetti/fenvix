module sn_two_blocks_index(input logic clk, input logic [7:0] a, input logic s, output logic [7:0] y);
  logic [7:0] x [0:7];
  always_comb begin x[0] = a; x[1] = a; x[4] = 0; x[5] = 0; x[{2'b10, s}] = x[2] + 1; end
  always_comb begin x[2] = 0; x[3] = 0; x[2] = x[s] + 1; x[6] = x[4] + x[5] + 1; end
  assign y = x[6];
endmodule
