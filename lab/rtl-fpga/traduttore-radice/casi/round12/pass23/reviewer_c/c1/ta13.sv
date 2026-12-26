
module ta13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb begin y=0; foreach(a[i]) begin if(i>12) continue; if(!a[i]) break; y=y+1; end end always_comb begin e=0; for(int i=12;i>=0;i--) begin if(!a[i]) break; e=e+1; end end endmodule 
