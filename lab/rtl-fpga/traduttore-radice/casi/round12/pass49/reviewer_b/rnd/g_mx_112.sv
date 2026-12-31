//C clk=2,ck2=6@1 rst
module su_g_mx_112(input [7:0] x, output [7:0] y); assign y = ~x; endmodule
module g_mx_112(input clk, ck2, rst, en, input [31:0] d, input [2:0] s, output logic [7:0] q0, y, z);
  logic [4:0][7:0] h;
  su_g_mx_112 u(.x(d[8*0 +: 8]), .y(h[0]));
  always_ff @(posedge clk or posedge rst) for (int i = 0; i < 4; i++) if (rst) h[i + 1] <= 0; else h[i + 1] <= h[i] + 8'(i);
  always_ff @(posedge clk) q0 <= h[1];
  assign y = h[(s % 5)]; always_comb begin z = 0; for (int i = 0; i <= 4; i++) z = {z[6:0], 1'b0} ^ h[i]; end
endmodule
