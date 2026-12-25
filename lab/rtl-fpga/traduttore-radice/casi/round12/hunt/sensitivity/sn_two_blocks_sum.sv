module sn_two_blocks_sum(input logic clk, input logic [7:0] a, b, output logic [7:0] y, output logic [1:0][7:0] x);
  logic [7:0] n;
  always_comb begin x[0] = a; n = 0; for (int i = 0; i < 100; i++) n = n + (x[1] ^ i); end
  always_comb x[1] = b + 1;
  assign y = n;
endmodule
