module d3(input clk, input [3:0] i, input [2:0] j, input [7:0] d, input [127:0] v, output logic [7:0] q, output logic [3:0] n, output logic [127:0] w, output logic [15:0] x);
 always_comb begin
  q = v[(16 - i)*8 - 1 -: 8]; n = v[100 - j*5 +: 4]; w = v; w[120 - j*8 +: 8] = d; w[64 + i -: 3] = d[2:0]; x = v[96 + i - j +: 16];
 end
endmodule
