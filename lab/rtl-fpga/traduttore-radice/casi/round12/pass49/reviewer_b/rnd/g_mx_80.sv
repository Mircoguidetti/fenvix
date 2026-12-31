//C clk=2,ck2=4 rst
module su_g_mx_80(input [0:0] x, output [0:0] y); assign y = ~x; endmodule
module g_mx_80(input clk, ck2, rst, en, input [3:0] d, input [2:0] s, output logic [0:0] q0, y, z);
  logic [19:0] h;
  for (genvar j = 0; j < 4; j++) assign h[((0) * 4 + (j)) * 1 +: 1] = h[((1) * 4 + (j)) * 1 +: 1] + 1'b1;
  always_ff @(posedge clk or posedge rst) for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) if (rst) h[((i + 1) * 4 + (j)) * 1 +: 1] <= 0; else h[((i + 1) * 4 + (j)) * 1 +: 1] <= h[((i) * 4 + (j)) * 1 +: 1] + 1'(i);
  always_ff @(posedge clk) q0 <= h[((4) * 4 + (0)) * 1 +: 1];
  assign y = h[(((s % 5)) * 4 + (s[0])) * 1 +: 1]; always_comb begin z = 0; for (int i = 0; i <= 4; i++) for (int j = 0; j < 4; j++) z = z + h[((i) * 4 + (j)) * 1 +: 1]; end
endmodule
