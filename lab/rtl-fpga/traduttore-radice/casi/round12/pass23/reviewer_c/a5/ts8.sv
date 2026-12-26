
module ts8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic A[4]; always_comb for(int i=0;i<4;i++) A[i]=a[i]; assign y=A.sum(); assign e=^a[3:0]; endmodule 
