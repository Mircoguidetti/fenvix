//T d_realp
module d_realp(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
localparam real F=1.5; localparam int N=int'(F*4); localparam int M=$rtoi(2.7); assign y=a+N; assign z=b*M;
endmodule
