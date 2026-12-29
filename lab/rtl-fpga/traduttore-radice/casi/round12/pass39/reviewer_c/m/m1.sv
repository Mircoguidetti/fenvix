// lane-swizzle dsp: booth radix4 with generate, csa tree by function returning struct, final add; signed 24x24
package bp; typedef struct packed {logic [49:0] s,c;} sc_t; function automatic sc_t csa(input logic [49:0] a,b,d); csa.s=a^b^d; csa.c=((a&b)|(a&d)|(b&d))<<1; endfunction endpackage
module m1 import bp::*; (input clk, input signed [23:0] a,b, input sub, input signed [47:0] c, output logic signed [48:0] r);
 logic [49:0] pp [13]; wire [24:0] be={b,1'b0};
 for (genvar i=0;i<12;i++) begin:b0 wire [2:0] t=be[2*i+:3]; wire n=t[2]&~&t[1:0]; wire o=t[0]^t[1]; wire tw=(t==3'b100)|(t==3'b011); wire signed [25:0] v=(o?26'(a):tw?26'(a)<<<1:26'sd0); assign pp[i]=50'($signed(n?~v:v))<<<(2*i); end
 always_comb begin pp[12]='0; for (int i=0;i<12;i++) pp[12][2*i]=be[2*i+2]&~(be[2*i+1]&be[2*i]); end
 sc_t l1[4], l2[3], l3; logic [49:0] w[3]; always_comb begin for (int i=0;i<4;i++) l1[i]=csa(pp[3*i],pp[3*i+1],pp[3*i+2]); l2[0]=csa(l1[0].s,l1[0].c,l1[1].s); l2[1]=csa(l1[1].c,l1[2].s,l1[2].c); l2[2]=csa(l1[3].s,l1[3].c,pp[12]); l3=csa(l2[0].s+l2[0].c,l2[1].s+l2[1].c,l2[2].s+l2[2].c); end
 logic signed [47:0] cq; logic sq; sc_t q; always_ff @(posedge clk) begin q<=l3; cq<=c; sq<=sub; r<=sq?cq-$signed(q.s+q.c):cq+$signed(q.s+q.c); end
endmodule
