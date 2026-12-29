module r1(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = 16'((x >>> 2) ** 2); endmodule
module r2(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + 16'((x >>> 2) ** 2); endmodule
module r3(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + 16'(x ** 2); endmodule
module r4(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + 16'(x * x); endmodule
module r5(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); logic signed [15:0] t; assign t = (x >>> 2) ** 2; assign z = y + t; endmodule
