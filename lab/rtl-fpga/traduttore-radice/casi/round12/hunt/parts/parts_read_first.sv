module parts_read_first(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] x);
  assign x[3:0] = a[3:0] + 4'd5;
  always_comb begin x[11:8] = x[3:0] + a[7:4]; x[7:4] = b[3:0]; end
endmodule
