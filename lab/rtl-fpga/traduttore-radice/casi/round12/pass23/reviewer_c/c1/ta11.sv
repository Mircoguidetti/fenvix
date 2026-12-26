
module ta11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb begin y=0; for(int i=0,j=7;i<j;i++,j--) begin y[i]=a[j]; y[j]=a[i]; end end assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule 
