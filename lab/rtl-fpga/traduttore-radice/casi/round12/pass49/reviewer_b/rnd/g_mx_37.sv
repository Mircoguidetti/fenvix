//C clk=2,ck2=6@1 rst
module su_g_mx_37(input [1:0] x, output [1:0] y); assign y = ~x; endmodule
module g_mx_37(input clk, ck2, rst, en, input [7:0] d, input [2:0] s, output logic [1:0] q0, y, z);
  logic [4:0][1:0] h;
  assign h[0] = d[2*0 +: 2] ^ q0;
  always_ff @(negedge clk) for (int i = 0; i < 4; i++) if (en) h[i + 1] <= en ? h[i] : h[i + 1];
  always_ff @(posedge clk) q0 <= h[2];
  assign y = h[(s % 5)]; always_comb begin z = 0; for (int i = 0; i <= 4; i++) z = z ^ h[i]; end
endmodule
