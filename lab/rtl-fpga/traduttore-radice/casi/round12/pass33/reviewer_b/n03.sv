module t(input clk, input [1:0][3:0] v, input [1:0][1:0] p, output logic [1:0][3:0] o); logic [1:0][3:0] rq;
  for (genvar a = 0; a < 2; a++) always_comb begin for (int i = 0; i < 4; i++) rq[a][i] = v[a][i] ^ v[1 - a][i]; o[a] = 0; for (int i = 0; i < 4; i++) begin automatic int k = (p[a] + i) % 4; o[a][i] = rq[a][3 - i]; end end
endmodule
