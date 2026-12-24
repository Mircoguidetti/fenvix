module g1(input clk, input [5:0] a, b, input [3:0] s, output reg q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t[s[1:0]]; t[1:0] = b[1:0]; end
endmodule
module g2(input clk, input [5:0] a, b, input [3:0] s, output reg q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t[1]; t[1:0] = b[1:0]; end
endmodule
module g3(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t ^ 1; t[1:0] = b[1:0]; end
endmodule
module g4(input clk, input [5:0] a, b, input [3:0] s, output reg q0, output [3:0] z);
  reg [3:0] t; assign z = t[3:0];
  always @* begin t[1:0] = a[1:0]; t[3:2] = a[3:2]; q0 = t[s[1:0]]; t[1:0] = b[1:0]; end
endmodule
module g5(input clk, input [5:0] a, b, input [3:0] s, output reg q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t[s[1:0]]; end
endmodule
