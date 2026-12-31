module t(input logic clk, input logic [5:0] e, input logic [1:0] a, input logic [2:0] b, input logic [6:0] c, input logic [4:0][2:0][6:0] d, output logic [4:0][20:0] o);
  logic [4:0][2:0][6:0] x, y; int t; 
  always_comb begin t = 0; x = y; for (int i = 0; i < 5; i++) begin for (int j = 0; j < 3; j++) begin if (d[i][j][0]) begin if (e[j]) begin if (!e[t % 4]) begin if (int'(t) >= 0 && int'(t) < 5 && int'(i) >= 0 && int'(i) < 3) x[t][i][5] = d[i][j]; end else begin if (int'(t) >= 0 && int'(t) < 5 && int'(b) >= 0 && int'(b) < 3) x[t][b][j % 7] = t; end if (int'(b) >= 0 && int'(b) < 5 && int'(a) >= 0 && int'(a) < 3) x[b][a][j % 7] = ((int'(b) >= 0 && int'(b) < 5 && int'((i + a) % 3) >= 0 && int'((i + a) % 3) < 3) ? x[b][(i + a) % 3] : c); if (c > 2) break; end t = t - i; if (d[i][j][0]) break; end if (int'(t % 5) >= 0 && int'(t % 5) < 5 && int'((i + a) % 3) >= 0 && int'((i + a) % 3) < 3) x[t % 5][(i + a) % 3] = ((int'(a) >= 0 && int'(a) < 5 && int'((i + a) % 3) >= 0 && int'((i + a) % 3) < 3) ? x[a][(i + a) % 3][0] : c); end  end end
  always_ff @(posedge clk) y <= x;
  for (genvar g = 0; g < 5; g++) assign o[g] = y[g];
endmodule
