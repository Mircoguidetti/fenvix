// top=top clocks=clk=2
module top #(parameter N=16)(input clk, rst_n, input [19:0] vpn, input [8:0] asid, input fl, wr, input [19:0] fv, input [8:0] fa, input [21:0] pte, input [1:0] lvl, output logic hit, output logic [21:0] ppn, output logic multi);
 typedef struct packed {logic g, u, x, w, r, v; logic [15:0] p;} pte_t; typedef struct packed {logic v; logic [1:0] sz; logic [8:0] a; logic [9:0] v1, v0; pte_t pte;} e_t; e_t e[N]; logic [N-1:0] m; logic [$clog2(N)-1:0] rp; logic [N-2:0] tree;
 always_comb begin hit=0; ppn='0; for (int i=0;i<N;i++) begin m[i] = e[i].v && (e[i].a==asid || e[i].pte.g) && e[i].v1==vpn[19:10] && (e[i].sz[0] || e[i].v0==vpn[9:0]); if (m[i]) begin hit=1; ppn |= {e[i].pte[21:10], e[i].sz[0]?vpn[9:0]:e[i].pte[9:0]}; end end multi = (m & (m-1))!=0; end
 always_comb begin int n; n=0; for (int l=0;l<$clog2(N);l++) begin rp[$clog2(N)-1-l]=tree[n]; n=2*n+1+int'(tree[n]); end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (e[i]) e[i]<='0; tree<='0; end else if (fl) foreach (e[i]) begin if (!e[i].pte.g || asid=='1) e[i].v<=0; end
  else begin if (wr) begin e[rp] <= '{v:1'b1, sz:lvl, a:fa, v1:fv[19:10], v0:fv[9:0], pte:pte}; end if (hit) for (int i=0;i<N;i++) if (m[i]) begin automatic int n = 0; for (int l=0;l<$clog2(N);l++) begin automatic logic b = 1'(i >> ($clog2(N)-1-l)); tree[n] <= ~b; n = 2*n+1+int'(b); end end end
endmodule
