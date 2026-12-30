module ge1(input logic [31:0] x, output logic [7:0] r); int k; assign k = 4; assign r = x[k*8 +: 8]; endmodule
module ge2(input logic [31:0] x, output logic [7:0] r); int k; assign k = 5; assign r = x[k*8 +: 8]; endmodule
module ge3(input logic [31:0] x, output logic [7:0] r); int k; assign k = 28; assign r = x[k +: 8]; endmodule
module ge4(input logic [31:0] x, output logic [7:0] r); function automatic logic [7:0] f(input logic [31:0] x, input int k); return x[k +: 8]; endfunction assign r = f(x,28); endmodule
module ge5(input logic [31:0] x, output logic [7:0] r); function automatic logic [7:0] f(input logic [31:0] x, input int k); return x[k +: 8]; endfunction assign r = f(x,40); endmodule
module ge6(input logic [31:0] x, output logic [7:0] r); int k; assign k = 40; assign r = x[k +: 8]; endmodule
module ge7(input logic [31:0] x, input logic [2:0] j, output logic [7:0] r); function automatic logic [7:0] f(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction assign r = f(x,j); endmodule
module ge8(input logic [31:0] x, input logic [2:0] j, output logic [7:0] r); assign r = x[j*8 +: 8]; endmodule
