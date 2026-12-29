module s4(input clk, input [5:0][49:0] a, output logic [49:0] x,y);
 typedef struct packed {logic [49:0] s,c;} sc_t;
 function automatic sc_t csa(input logic [49:0] a,b,d); csa.s=a^b^d; csa.c=((a&b)|(a&d)|(b&d))<<1; endfunction
 sc_t w[2]; sc_t l3; always_comb begin for (int i=0;i<2;i++) w[i]=csa(a[3*i],a[3*i+1],a[3*i+2]); l3=csa(w[0].s,w[0].c,w[1].s); end
 always_ff @(posedge clk) begin x<=l3.s; y<=l3.c^w[1].c; end
endmodule
