module s2(input clk, input [49:0] a,b,d, output logic [49:0] x,y);
 typedef struct packed {logic [49:0] s,c;} sc_t; sc_t w; always_comb begin w.s=a^b^d; w.c=((a&b)|(a&d)|(b&d))<<1; end
 always_ff @(posedge clk) begin x<=w.s; y<=w.c; end
endmodule
