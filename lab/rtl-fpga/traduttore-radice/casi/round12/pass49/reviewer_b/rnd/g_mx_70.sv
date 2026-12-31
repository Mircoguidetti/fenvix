//C clk=2,ck2=4 rst
module su_g_mx_70(input [7:0] x, output [7:0] y); assign y = ~x; endmodule
module g_mx_70(input clk, ck2, rst, en, input [23:0] d, input [2:0] s, output logic [7:0] q0, y, z);
  logic [0:3][7:0] h;
  assign h[0] = h[1] + 1'b1;
  always_ff @(posedge clk) for (int i = 0; i < 3; i++) h[i + 1] <= en ? h[i] : h[i + 1];
  always_ff @(posedge ck2) q0 <= h[3];
  assign y = h[(s % 4)]; always_comb begin z = 0; for (int i = 0; i <= 3; i++) z = z + h[i]; end
endmodule
