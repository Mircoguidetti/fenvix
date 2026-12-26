
module tf11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); int q[3]; always_comb foreach(q[i]) q[i]=i-1; always_comb begin y=0; foreach(q[i]) if(q[i]<0) y=y+1; end assign e=1; endmodule 
