module s1(input clk, input [49:0] a,b,d, output logic [49:0] x,y);
 typedef struct packed {logic [49:0] s,c;} sc_t;
 function automatic sc_t csa(input logic [49:0] a,b,d); csa.s=a^b^d; csa.c=((a&b)|(a&d)|(b&d))<<1; endfunction
 sc_t w; always_comb w=csa(a,b,d);
 always_ff @(posedge clk) begin x<=w.s; y<=w.c; end
endmodule
