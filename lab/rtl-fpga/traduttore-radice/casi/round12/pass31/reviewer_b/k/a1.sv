module a1 #(parameter int unsigned N=6)(input clk, input rst_n, input [N-1:0] irq, input [N-1:0][2:0] prio, input [2:0] th, input ack, output logic [$clog2(N+1)-1:0] id, output logic req, output logic [N-1:0] ip);
 logic [2:0] mx; logic [N-1:0] claim, act; 
 always_comb begin mx=th; id='0; foreach(ip[i]) if(ip[i] && prio[i]>mx) begin mx=prio[i]; id=(i+1); end end assign req = id!=0; always_comb begin claim='0; if(ack&&req) claim[id-1]=1'b1; end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin ip<='0; act<='0; end else begin ip<=(ip|(irq&~act))&~claim; act<=(act|claim)&irq; end
endmodule
