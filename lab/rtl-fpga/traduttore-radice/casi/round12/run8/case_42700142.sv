//C clk=2
module case_42700142(input clk, input [5:0] a, input [5:0] b, input [3:0] s, output reg [0:0] q0, output reg [0:0] q1, output [4:0] z);
  reg [5:0] t; integer i; assign z = t[4:0];
  always @* begin t[4:0] = a[4:0]; if (s[3]) q0 = t[s[1:0]]; else q0 = t[4:0]; if (s[0]) t[4:3] = b[1:0]; q1 = (s[2] ? t : a); for (i = 0; i < 5; i = i + 1) t[i] = t[0]; end
endmodule
