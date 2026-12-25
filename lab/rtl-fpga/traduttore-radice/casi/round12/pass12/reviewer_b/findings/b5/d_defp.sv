//T d_defp
module d_defp(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
sub u(a,y); defparam u.K=5; sub #(9) v(b,z[7:0]); assign z[15:8]=0; endmodule module sub(input [7:0] a,output [7:0] y); parameter K=1; assign y=a*K;
endmodule
