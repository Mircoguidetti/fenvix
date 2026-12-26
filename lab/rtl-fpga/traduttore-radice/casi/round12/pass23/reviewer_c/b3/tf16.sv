
module tf16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb begin y=0; for(byte i=3;i>=0;i--) y=y*2+a[i]; end assign e=a[3:0]; endmodule 
