//T d_par2d
module d_par2d(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
localparam int T[2][3]='{'{1,2,3},'{4,5,6}}; assign y=T[a[0]][b[0]]; assign z=T[1][2]*a;
endmodule
