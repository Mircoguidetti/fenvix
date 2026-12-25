module parts_unpacked(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] q);
  logic [3:0] x [0:2];
  assign x[0] = a[3:0] + 4'd5;
  always_comb begin x[1] = b[4:1]; if (c) x[1] = x[0] ^ b[3:0]; end
  assign x[2] = x[1] + x[0];
  assign q = {x[2], x[1], x[0]};
endmodule
