//C clk=2
module case_42702719(input clk, input [32:0] a, input [32:0] b, input [3:0] s, output reg [0:0] q0, output reg [0:0] q1, output [14:0] z);
  reg [32:0] t; integer i; assign z = t[14:0];
  always @* begin t[32:15] = {18{s[2]}}; if (s[0]) t[32] = b[0]; end
  always @* begin t[14:0] = (a[14:0] ^ b[14:0]); if (s[2]) q0 = t + a; else q0 = t[s[1:0]]; t[13:12] = a[1:0]; q1 = t; for (i = 0; i < 15; i = i + 1) t[i] = t[i] ^ a[0]; t[14:6] = {9{s[3]}}; end
endmodule
