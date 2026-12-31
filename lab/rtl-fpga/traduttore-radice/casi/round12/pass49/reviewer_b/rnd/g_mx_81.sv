//C clk=2,ck2=4 rst
module su_g_mx_81(input [0:0] x, output [0:0] y); assign y = ~x; endmodule
module g_mx_81(input clk, ck2, rst, en, input [1:0] d, input [2:0] s, output logic [0:0] q0, y, z);
  logic [2:0][0:0] h;
  always_latch if (!clk) h[0] = d[1*0 +: 1];
  always_ff @(posedge clk) for (int i = 0; i < 2; i++) if (en) h[i + 1] <= h[i] + h[i];
  always_ff @(posedge clk) q0 <= h[2];
  assign y = h[(s % 3)]; always_comb begin z = 0; for (int i = 0; i <= 2; i++) z = z + h[i]; end
endmodule
