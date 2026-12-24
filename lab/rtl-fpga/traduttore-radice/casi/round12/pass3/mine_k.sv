module k1(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t >> s[1:0]; t[1:0] = b[1:0]; end
endmodule
module k2(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = |t[3:0]; t[1:0] = b[1:0]; end
endmodule
module k3(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t < a; t[1:0] = b[1:0]; end
endmodule
module k4(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = {t[3:0],t[2]}; t[1:0] = b[1:0]; end
endmodule
module k5(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t[3:0] >> s[1:0]; t[1:0] = b[1:0]; end
endmodule
module k6(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t[s[1:0] +: 2]; t[1:0] = b[1:0]; end
endmodule
module k7(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t[{1'b0,s[0]}*2 +: 2]; t[1:0] = b[1:0]; end
endmodule
module k8(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = s[2] ? t[3:0] : b; t[1:0] = b[1:0]; end
endmodule
module k9(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t[3:0]==b[3:0]; t[1:0] = b[1:0]; end
endmodule
module k10(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t * b; t[1:0] = b[1:0]; end
endmodule
module k11(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t[s]; t[1:0] = b[1:0]; end
endmodule
module k12(input clk, input [5:0] a, b, input [3:0] s, output reg [3:0] q0, output [3:0] z);
  reg [5:0] t; assign z = t[3:0];
  always @* begin t[3:0] = a[3:0]; q0 = t[3 - s[1:0]]; t[1:0] = b[1:0]; end
endmodule
