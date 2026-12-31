//C clk=2,ck2=4 rst
module su_g_mx_32(input [0:0] x, output [0:0] y); assign y = ~x; endmodule
module g_mx_32(input clk, ck2, rst, en, input [1:0] d, input [2:0] s, output logic [0:0] q0, y, z);
  logic [2:0][1:0][0:0] h;
  for (genvar j = 0; j < 2; j++) assign h[0][j] = d[1*j +: 1] ^ q0;
  always_ff @(posedge clk or posedge rst) for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) if (rst) h[i + 1][j] <= '1; else if (en) h[i + 1][j] <= h[i][j] + 1'(i);
  always_ff @(posedge clk) q0 <= h[0][1];
  assign y = h[(s % 3)][s[0]]; always_comb begin z = 0; for (int i = 0; i <= 2; i++) for (int j = 0; j < 2; j++) z = z ^ h[i][j]; end
endmodule
