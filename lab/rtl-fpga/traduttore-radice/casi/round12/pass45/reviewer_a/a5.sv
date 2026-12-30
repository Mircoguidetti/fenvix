module a5(input clk, input [1:0] a, input [2:0] i, input [255:0] d, input [3:0] en, output logic [31:0] y [2]);
 logic [7:0][31:0] s [2][3];
 function automatic logic [7:0][31:0] f(input logic [7:0][31:0] x, input [2:0] k);
   logic [7:0][31:0] t [2]; t[0] = x; t[1] = '1;
   for (int j = 0; j < 8; j++) begin if (j == k) return t[0]; t[j[0]][j] = t[~j[0]][7-j] + 1; if (x[j][0]) t[1][j][15:0] = t[0][j][31:16]; end
   return t[1];
 endfunction
 always_ff @(posedge clk) begin
  for (int p = 0; p < 2; p++) for (int q = 0; q < 3; q++) begin
   if (en[p]) s[p][q] = f(d, i);
   s[p][q][i] = s[p][(q+1)%3][q] ^ 32'(q);
   s[p][a%3][q+1][7:0] = s[1-p][q][q+1][15:8];
  end
  y[0] <= s[0][a%3][i]; y[1] <= s[1][2][4];
 end
endmodule
