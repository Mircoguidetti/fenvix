module sn_two_blocks_unpacked(input logic clk, input logic [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:1]; logic [7:0] m [0:99];
  always_comb begin x[0] = a; for (int i = 0; i < 100; i++) m[i] = x[1] + i; end
  always_comb x[1] = b;
  assign y = m[7];
endmodule
