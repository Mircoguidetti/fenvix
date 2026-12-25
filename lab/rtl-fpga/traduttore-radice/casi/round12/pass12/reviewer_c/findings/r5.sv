// the same without the loop of whole variables
module r5(input clk, input [2:0] a, output logic y);
  always_comb begin : k logic u; if (a[1]) u = a[0]; y = a[1] & u; end
endmodule
