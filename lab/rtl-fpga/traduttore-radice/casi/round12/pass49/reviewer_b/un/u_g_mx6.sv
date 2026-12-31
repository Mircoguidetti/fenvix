//C clk=2,ck2=4 rst
module su_u_g_mx6(input [7:0] x, output [7:0] y); assign y = ~x; endmodule
module u_g_mx6(input clk, ck2, rst, en, input [23:0] d, input [2:0] s, output logic [7:0] q0, y, z);
  logic [7:0] h [3:0];
  su_u_g_mx6 u(.x(d[8*0 +: 8]), .y(h[0]));
  always_ff @(posedge clk or posedge rst) for (int i = 0; i < 3; i++) if (rst) h[i + 1] <= 0; else if (en) h[i + 1] <= h[i] + h[i];
  always_ff @(posedge clk) q0 <= h[1];
  assign y = h[(s % 4)]; always_comb begin z = 0; for (int i = 0; i <= 3; i++) z = z ^ h[i]; end
endmodule
