module g1 #(parameter int CH=2,D=4)(input logic clk,rst_n, input logic [CH-1:0] push,pop, input logic [CH-1:0][7:0] din, output logic [CH-1:0][7:0] dout, output logic [CH-1:0] full,empty);
 typedef struct {logic [7:0] m[D]; logic [2:0] c; logic [1:0] w,r;} q_t; q_t q[CH];
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) for (int i=0;i<CH;i++) begin q[i].c<=0; q[i].w<=0; q[i].r<=0; end else for (int i=0;i<CH;i++) begin automatic logic pu=push[i]&&q[i].c!=D, po=pop[i]&&q[i].c!=0; if (pu) begin q[i].m[q[i].w]<=din[i]; q[i].w<=q[i].w+1; end if (po) q[i].r<=q[i].r+1; q[i].c<=q[i].c+pu-po; end
 always_comb foreach (dout[i]) begin dout[i]=q[i].m[q[i].r]; full[i]=q[i].c==D; empty[i]=q[i].c==0; end
endmodule
