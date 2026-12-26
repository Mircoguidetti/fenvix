
module ts9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic A[4]; always_comb for(int i=0;i<4;i++) A[i]=a[i]; always_comb if(A.sum()==2) y=1; else y=0; assign e=0; endmodule 
