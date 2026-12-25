module sn_two_blocks_bits(input logic clk, input logic [7:0] b, input logic [99:0] a, output logic [7:0] y);
  logic [107:0] x;
  always_comb begin for (int i = 0; i < 100; i++) x[i] = a[99 - i]; y = x[107:100]; end
  always_comb x[107:100] = b;
endmodule
