//C clk=2
module case_42702214(input clk, input [5:0] a, input [5:0] b, input [3:0] s, output reg [8:0] q0, output [3:0] z);
  reg [5:0] t; integer i; assign z = t[3:0];
  always @* begin t[3:0] = b[3:0]; q0 = t[s[1:0]]; for (i = 0; i < 4; i = i + 1) t[i] = t[0]; t[3:3] = b[0:0]; end
endmodule
