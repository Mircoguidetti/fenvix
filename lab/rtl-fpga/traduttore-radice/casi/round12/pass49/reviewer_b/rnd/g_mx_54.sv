//C clk=2,ck2=6@1 rst
module su_g_mx_54(input [1:0] x, output [1:0] y); assign y = ~x; endmodule
module g_mx_54(input clk, ck2, rst, en, input [5:0] d, input [2:0] s, output logic [1:0] q0, y, z);
  logic [23:0] h;
  for (genvar j = 0; j < 3; j++) assign h[((0) * 3 + (j)) * 2 +: 2] = en ? d[2*j +: 2] : h[((1) * 3 + (j)) * 2 +: 2];
  always_ff @(posedge clk) for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) if (rst) h[((i + 1) * 3 + (j)) * 2 +: 2] <= 0; else h[((i + 1) * 3 + (j)) * 2 +: 2] <= h[((i) * 3 + (j)) * 2 +: 2] + 2'(i);
  always_ff @(posedge clk) q0 <= h[((2) * 3 + (1)) * 2 +: 2];
  assign y = h[(((s % 4)) * 3 + (s[0])) * 2 +: 2]; always_comb begin z = 0; for (int i = 0; i <= 3; i++) for (int j = 0; j < 3; j++) z = {z[0:0], 1'b0} ^ h[((i) * 3 + (j)) * 2 +: 2]; end
endmodule
