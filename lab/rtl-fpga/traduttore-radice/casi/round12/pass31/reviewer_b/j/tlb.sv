module tlb(input clk, input rst, input [26:0] vpn, input [8:0] asid, input req, input wr, input [2:0] wi, input [26:0] wvpn, input [8:0] wasid, input [19:0] wppn, input wg, output logic hit, output logic [19:0] ppn, output logic [2:0] way);
 typedef struct packed { logic v; logic g; logic [8:0] asid; logic [26:0] vpn; logic [19:0] ppn; } e_t; e_t e[8]; logic [7:0] m;
 always_comb begin hit=0; ppn='0; way='0; for(int i=0;i<8;i++) begin m[i]= e[i].v && e[i].vpn==vpn && (e[i].g || e[i].asid==asid); if(m[i] && !hit) begin hit=req; ppn=e[i].ppn; way=3'(i); end end end
 always_ff @(posedge clk) if(rst) for(int i=0;i<8;i++) e[i].v<=0; else if(wr) e[wi]<='{1'b1,wg,wasid,wvpn,wppn};
endmodule
