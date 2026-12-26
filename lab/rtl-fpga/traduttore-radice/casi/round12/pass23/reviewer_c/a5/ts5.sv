
module ts5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input int q); logic [3:0] A[4]; for(int i=0;i<4;i++) A[i]=15; return A.sum(); endfunction localparam S=f(0); assign y=S; assign e=12; endmodule 
