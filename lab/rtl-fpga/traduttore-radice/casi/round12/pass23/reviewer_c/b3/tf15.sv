
module tf15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb begin y=0; for(logic signed [3:0] i=-3;i<=3;i++) y=y+(i*i); end assign e=28; endmodule 
