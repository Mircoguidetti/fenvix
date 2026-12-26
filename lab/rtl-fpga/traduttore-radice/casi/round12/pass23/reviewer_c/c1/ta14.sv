
module ta14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] m[2][3]; always_comb foreach(m[i,j]) m[i][j]=a[7:0]+i*3+j; always_comb begin y=0; foreach(m[i]) foreach(m[i][j]) y=y*2+m[i][j]; end always_comb begin e=0; for(int k=0;k<6;k++) e=e*2+8'(a[7:0]+k); end endmodule 
