//C n03 clk=2
module n03(input clk, input [3:0] a, b, output logic [3:0] o);
  logic [2:0][3:0] s; assign s[0] = a; assign o = s[2]; logic [1:0][3:0] w;
  for (genvar k = 0; k < 2; k++) begin : g logic [3:0] t; always_comb begin t = '0; for (int i = 0; i < 4; i++) t[i] = s[k][i] & b[i]; s[k+1] = s[k] ^ w[k]; end assign w[k] = t + 1; end
endmodule
