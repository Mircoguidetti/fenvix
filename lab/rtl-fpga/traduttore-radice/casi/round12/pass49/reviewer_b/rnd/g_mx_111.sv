//C clk=2,ck2=6@1 rst
module su_g_mx_111(input [0:0] x, output [0:0] y); assign y = ~x; endmodule
module g_mx_111(input clk, ck2, rst, en, input [3:0] d, input [2:0] s, output logic [0:0] q0, y, z);
  logic [4:0] h;
  assign h[((0)) * 1 +: 1] = h[((1)) * 1 +: 1] + 1'b1;
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) if (rst) h[((i + 1)) * 1 +: 1] <= '1; else h[((i + 1)) * 1 +: 1] <= h[((i)) * 1 +: 1];
  always_ff @(posedge clk) q0 <= h[((1)) * 1 +: 1];
  assign y = h[(((s % 5))) * 1 +: 1]; always_comb begin z = 0; for (int i = 0; i <= 4; i++) z = z ^ h[((i)) * 1 +: 1]; end
endmodule
