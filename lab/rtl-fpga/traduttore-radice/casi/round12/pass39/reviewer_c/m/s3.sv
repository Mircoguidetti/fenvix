module s3(input clk, input [2:0][49:0] a, output logic [49:0] x,y);
 typedef struct packed {logic [49:0] s,c;} sc_t;
 function automatic sc_t csa(input logic [49:0] a,b,d); csa.s=a^b^d; csa.c=((a&b)|(a&d)|(b&d))<<1; endfunction
 sc_t w; always_comb w=csa(csa(a[0],a[1],a[2]).s,a[1],a[2]);
 always_ff @(posedge clk) begin x<=w.s; y<=w.c; end
endmodule
