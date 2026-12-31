//C clk=2,ck2=6@1 rst
module su_g_mx_41(input [1:0] x, output [1:0] y); assign y = ~x; endmodule
module g_mx_41(input clk, ck2, rst, en, input [7:0] d, input [2:0] s, output logic [1:0] q0, y, z);
  logic [9:0] h;
  assign h[((0)) * 2 +: 2] = en ? d[2*0 +: 2] : h[((1)) * 2 +: 2];
  always_ff @(negedge clk) for (int i = 0; i < 4; i++) if (rst) h[((i + 1)) * 2 +: 2] <= 0; else if (en) h[((i + 1)) * 2 +: 2] <= en ? h[((i)) * 2 +: 2] : h[((i + 1)) * 2 +: 2];
  always_ff @(posedge clk) q0 <= h[((2)) * 2 +: 2];
  assign y = h[(((s % 5))) * 2 +: 2]; always_comb begin z = 0; for (int i = 0; i <= 4; i++) z = {z[0:0], 1'b0} ^ h[((i)) * 2 +: 2]; end
endmodule
