module t(input clk, input [31:0] a, input [2:0] s, output logic [7:0] y,e);
int n; 
always_comb begin y=0; n=a[1:0]; unique if (n==1) y=1; else if (n++ == 0) y=2; else if (n==1) y=3; else y=4; end
always_comb begin e=0; if (a[1:0]==1) e=1; else if (a[1:0]==0) e=2; else e=4; end
endmodule
