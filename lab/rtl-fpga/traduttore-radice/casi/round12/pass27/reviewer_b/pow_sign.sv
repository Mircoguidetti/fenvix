module ps1(input signed [31:0] a, input signed [31:0] b, input [31:0] u, output [31:0] r); assign r = u + a ** b; endmodule
module ps2(input signed [31:0] a, input signed [2:0] b, input [31:0] u, output [31:0] r); assign r = u + a ** b; endmodule
module ps3(input signed [7:0] a, input signed [2:0] b, input [31:0] u, output [31:0] r); assign r = u + a ** b; endmodule
module ps4(input signed [31:0] a, input signed [2:0] b, input [31:0] u, output r); assign r = u > a ** b; endmodule
module ps5(input signed [31:0] a, input signed [2:0] b, input [31:0] u, output [31:0] r); wire [31:0] w = a; assign r = w ** b; endmodule
module ps6(input signed [31:0] a, input signed [31:0] b, input [31:0] u, output [31:0] r); assign r = u + a / b; endmodule
module ps7(input signed [31:0] a, input signed [31:0] b, input [31:0] u, output [31:0] r); assign r = u + (a >>> b[4:0]); endmodule
