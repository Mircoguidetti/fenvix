module sn_two_blocks_chain(input logic clk, input logic [7:0] a, output logic [15:0] y);
  logic [15:0] x [0:199];
  always_comb begin x[0] = 16'(a); for (int i = 1; i < 100; i++) x[2 * i] = x[2 * i - 1] + 1; end
  always_comb for (int i = 0; i < 100; i++) x[2 * i + 1] = x[2 * i] + 1;
  assign y = x[199];
endmodule
