//C clk=2,ck2=4 rst
module su_g_mx_139(input [1:0] x, output [1:0] y); assign y = ~x; endmodule
module g_mx_139(input clk, ck2, rst, en, input [5:0] d, input [2:0] s, output logic [1:0] q0, y, z);
  logic [3:0][2:0][1:0] h;
  for (genvar j = 0; j < 3; j++) assign h[0][j] = d[2*j +: 2];
  always_ff @(posedge clk or posedge rst) for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) if (rst) h[i + 1][j] <= '1; else h[i + 1][j] <= en ? h[i][j] : h[i + 1][j];
  always_ff @(posedge clk) q0 <= h[2][1];
  assign y = h[(s % 4)][s[0]]; always_comb begin z = 0; for (int i = 0; i <= 3; i++) for (int j = 0; j < 3; j++) z = {z[0:0], 1'b0} ^ h[i][j]; end
endmodule
