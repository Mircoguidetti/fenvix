module parts_both_in_if(input logic clk, input logic c, input logic [7:0] a, b, output logic [7:0] x);
  assign x[3:0] = a[3:0] + 4'd5;
  always_comb if (c) x[7:4] = x[3:0]; else x[7:4] = b[3:0];
endmodule
