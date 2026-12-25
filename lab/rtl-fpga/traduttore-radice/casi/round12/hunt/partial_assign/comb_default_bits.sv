module comb_default_bits(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] q, output logic [7:0] w);
  always_comb begin q = '0; q[i] = d[0]; q[j +: 2] = d[2:1]; w = q; w[7-i] = ~q[i]; end
endmodule
