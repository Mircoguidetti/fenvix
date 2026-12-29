module w8(input longint a, input logic signed [2:0] b, input logic [31:0] d, output logic y); wire [0:31] v = d; assign y = v[31 - (a+b)]; endmodule
module x1(input logic [39:0] a, input logic [15:0] d, output logic [3:0] y); wire [16:1] v = d; assign y = v[(a - 40'd1) +: 4]; endmodule
module x2(input logic [63:0] a, input logic [7:0] d, output logic y); wire [7:0] v = d; assign y = v[64'd7 - a]; endmodule
module x3(input logic [63:0] a, input logic [7:0] d, output logic [1:0] y); wire [7:0] v = d; assign y = v[64'd7 - a -: 2]; endmodule
