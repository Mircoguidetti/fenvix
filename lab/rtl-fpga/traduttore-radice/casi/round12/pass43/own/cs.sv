module k2(input signed [15:0] x, output logic signed [39:0] y); localparam logic signed [3:0][3:0] C = 16'hf123; assign y = 40'(C); endmodule
module k3(input signed [15:0] x, output logic signed [39:0] y); localparam logic signed [3:0][3:0] C = 16'hf123; assign y = 40'(C)+C[x[1:0]]; endmodule
module k4(input signed [15:0] x, output logic signed [39:0] y); localparam logic signed [3:0][3:0] C = 16'hf123; localparam logic signed [3:0] D=C[1]; localparam logic signed [39:0] E=40'(C); assign y = E+D; endmodule
module k5(input signed [15:0] x, output logic signed [39:0] y); localparam logic signed [3:0][3:0] C = 16'hf123; localparam logic signed [39:0] E=40'(C); localparam [3:0] D=C[1]; assign y = E+D; endmodule
module k6(input signed [15:0] x, output logic signed [39:0] y); localparam logic signed [3:0][3:0] C = 16'hf123; assign y = 40'(C)+C[1]; endmodule
