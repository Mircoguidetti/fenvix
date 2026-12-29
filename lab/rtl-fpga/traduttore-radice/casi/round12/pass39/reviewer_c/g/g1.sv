// whole-array read of a split var through a function + part undriven, element width 100, order of clocked blocks reading border fed by blocking
module g1(input clk, input rst, input [99:0] d, input [2:0] i, input [6:0] b, output logic [99:0] q, output logic o, output logic [2:0] c);
 logic [99:0] h [0:5];
 function automatic logic [2:0] cn(input logic [5:0] x); cn=0; foreach(x[k]) cn+=3'(x[k]); endfunction
 always_comb begin h[0]=d; h[5]=h[4]^h[2]; end
 always_ff @(posedge clk) for (int k=1;k<5;k++) if (rst) h[k]<=100'(k); else begin h[k][49:0]<=h[k-1][99:50]; h[k][99:50]<=h[k-1][49:0]+h[5][49:0]; end
 assign q=h[i]; assign o=h[i][b]; assign c=cn({h[0][0],h[1][0],h[2][0],h[3][0],h[4][0],h[5][0]});
endmodule
