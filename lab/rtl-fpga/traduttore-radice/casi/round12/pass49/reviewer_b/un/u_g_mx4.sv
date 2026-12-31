//C clk=2,ck2=4 rst
module su_u_g_mx4(input [7:0] x, output [7:0] y); assign y = ~x; endmodule
module u_g_mx4(input clk, ck2, rst, en, input [31:0] d, input [2:0] s, output logic [7:0] q0, y, z);
  logic [7:0] h [0:4];
  assign h[0] = d[8*0 +: 8];
  always_ff @(posedge clk or posedge rst) for (int i = 0; i < 4; i++) if (rst) h[i + 1] <= '1; else h[i + 1] <= h[i];
  always_ff @(posedge clk) q0 <= h[1];
  assign y = h[(s % 5)]; always_comb begin z = 0; for (int i = 0; i <= 4; i++) z = {z[6:0], 1'b0} ^ h[i]; end
endmodule
