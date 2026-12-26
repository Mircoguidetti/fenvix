
module tw24(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [63:0] f(input int n); logic [7:0][7:0] v; v=0; for(int i=0;i<n;i++) for(int j=0;j<n;j++) v[i][j]=1; return v; endfunction assign y=f(9); assign e='1; endmodule 
