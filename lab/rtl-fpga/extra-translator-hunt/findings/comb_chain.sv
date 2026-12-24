// Silent error. One vector written in three parts, each part from the lower ones. No loop:
// every bit has one right value. Verilator with public signals runs the second line
// before the first one, so x[7:4] comes from the old x[3:0], and x[11:8] from that x[7:4].
// Same root as comb_two_blocks. Verilator says UNOPTFLAT, the translator says nothing.
module comb_chain(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] x);
  assign x[3:0] = a[3:0] + 4'd5;
  always_comb begin
    x[7:4] = b[4:1];
    if (c) x[7:4] = x[3:0] ^ b[3:0];
  end
  assign x[11:8] = x[7:4] + x[3:0] + a[7:4];
endmodule
