
module ta2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb begin automatic int k=0; y=0; do begin y[k]=a[k]; k++; end while(k<5&&a[k]); end always_comb begin e=0; e[0]=a[0]; for(int k=1;k<5;k++) begin if(!a[k]) break; e[k]=1; end end endmodule 
