
module ts10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] A[2][2]; always_comb for(int i=0;i<4;i++) A[i/2][i%2]=a[i*4+:4]; assign y=A[0].sum(); logic [3:0] z; assign z=A[0][0]+A[0][1]; assign e=z; endmodule 
