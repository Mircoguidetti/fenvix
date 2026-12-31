//C n02 clk=2
module n02(input clk, input [3:0] a, b, output logic [3:0] o);
  logic [2:0][3:0] s; assign s[0] = a; assign o = s[2];
  for (genvar k = 0; k < 2; k++) begin : g always_comb begin s[k+1] = s[k] ^ b; end end
endmodule
