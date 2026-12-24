//C clk=2
module q2(input clk, input [31:0] d, input [1:0] s, output logic [3:0] k);
  always_comb k = d[31 - s*4 -: 4];
endmodule
