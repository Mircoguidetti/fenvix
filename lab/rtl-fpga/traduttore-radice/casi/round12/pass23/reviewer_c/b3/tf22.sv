
module tf22(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [3:-4] f(input logic [3:-4] q); f=0; for(int i=-4;i<=3;i++) f[-1-i]=q[i]; endfunction assign y=f(a); assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule 
