//C clk=2,ck2=6@1 rst
module su_g_mx_18(input [7:0] x, output [7:0] y); assign y = ~x; endmodule
module g_mx_18(input clk, ck2, rst, en, input [23:0] d, input [2:0] s, output logic [7:0] q0, y, z);
  logic [3:0][2:0][7:0] h;
  always_comb for (int j = 0; j < 3; j++) h[0][j] = d[8*j +: 8];
  always_ff @(posedge clk) for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) if (rst) h[i + 1][j] <= '1; else h[i + 1][j] <= h[i][j];
  always_ff @(posedge clk) q0 <= h[1][0];
  assign y = h[(s % 4)][s[0]]; always_comb begin z = 0; for (int i = 0; i <= 3; i++) for (int j = 0; j < 3; j++) z = {z[6:0], 1'b0} ^ h[i][j]; end
endmodule
