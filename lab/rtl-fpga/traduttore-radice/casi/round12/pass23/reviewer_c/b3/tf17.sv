
module tf17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb begin y=0; for(logic [2:0] i=0;i<5;i++) y[i]=a[i]; end assign e=a[4:0]; endmodule 
