//C u2 clk=2
module u2(input clk, input [3:0][3:0][7:0] m, input [2:0] last, input [3:0] en, output logic [9:0] s, output logic [3:0][9:0] r);
  always_comb begin s = '0; r = '0; for (int i = 0; i < 4; i++) begin if (!en[i]) continue; for (int j = 0; j < 4; j++) begin if (j > last) break; s += 10'(m[i][j]); r[i] += 10'(m[i][j]); end end end
endmodule
