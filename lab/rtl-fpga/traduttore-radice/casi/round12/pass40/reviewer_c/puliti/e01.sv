// HBM style command scheduler: bank state machines, timers, FR-FCFS choice, refresh, write drain with hysteresis
module e01 #(parameter int B=4, Q=6) (input logic clk, rst_n, input logic rv, rw, input logic [1:0] rb, input logic [5:0] rr, input logic [3:0] rc, output logic rdy, output logic [2:0] cmd, output logic [1:0] cb, output logic [5:0] ca, output logic [B-1:0] open, output logic drain, output logic [2:0] qn);
  localparam logic [3:0] tRCD=4'd5, tRP=4'd4, tRAS=4'd9; localparam [7:0] tREFI = 8'd117;
  typedef struct packed { logic v, w; logic [1:0] b; logic [5:0] r; logic [3:0] c; logic [3:0] age; } q_t; q_t [Q-1:0] q; logic [B-1:0][5:0] row; logic [B-1:0][3:0] trcd, trp, tras; logic [7:0] refc; logic refp; logic [2:0] w;
  logic [Q-1:0] hit, act, pre; logic [Q-1:0] h2; logic [2:0] pick; logic pv; logic [3:0] best; logic [2:0] fr; logic fv;
  assign qn = 3'($countones({q[0].v,q[1].v,q[2].v,q[3].v,q[4].v,q[5].v}));
  always_comb begin w='0; for (int i=0;i<Q;i++) w += 3'(q[i].v & q[i].w); end
  always_comb for (int i=0;i<Q;i++) begin hit[i] = q[i].v && open[q[i].b] && row[q[i].b]==q[i].r && trcd[q[i].b]==0 && (q[i].w==drain); act[i] = q[i].v && !open[q[i].b] && trp[q[i].b]==0 && !refp; pre[i] = q[i].v && open[q[i].b] && row[q[i].b]!=q[i].r && tras[q[i].b]==0; end
  always_comb begin h2 = |hit ? hit : |act ? act : pre; pv=0; pick='0; best='0; for (int i=0;i<Q;i++) if (h2[i] && (!pv || q[i].age > best)) begin pv=1; pick=3'(i); best=q[i].age; end end
  always_comb begin fv=0; fr=0; for (int i=0;i<Q;i++) if (!fv && !q[i].v) begin fv=1; fr=3'(i); end end assign rdy=fv;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q<='0; open<='0; row<='0; trcd<='0; trp<='0; tras<='0; refc<='0; refp<=0; cmd<=0; cb<=0; ca<=0; drain<=0; end else begin
    refc <= refc==tREFI-1 ? '0 : refc+1; if (refc==tREFI-1) refp<=1; cmd<='0;
    for (int b=0;b<B;b++) begin if (trcd[b]!=0) trcd[b]<=trcd[b]-1; if (trp[b]!=0) trp[b]<=trp[b]-1; if (tras[b]!=0) tras[b]<=tras[b]-1; end
    for (int i=0;i<Q;i++) if (q[i].v && !(&q[i].age)) q[i].age <= q[i].age+1;
    if (w>=4) drain<=1; else if (w<=1) drain<=0;
    if (refp && open=='0 && trp=='0) begin cmd<=3'd5; refp<=0; for (int b=0;b<B;b++) trp[b]<=4'd12; end
    else if (refp && |open) begin for (int b=B-1;b>=0;b--) if (open[b] && tras[b]==0) begin cmd<=3'd4; cb<=2'(b); end for (int b=0;b<B;b++) if (open[b] && tras[b]==0) begin open[b]<=0; trp[b]<=tRP; break; end end
    else if (pv) begin cb<=q[pick].b; if (|hit) begin cmd<={2'b01,q[pick].w}; ca<=6'(q[pick].c); q[pick].v<=0; end else if (|act) begin cmd<=3'd1; ca<=q[pick].r; open[q[pick].b]<=1; row[q[pick].b]<=q[pick].r; trcd[q[pick].b]<=tRCD; tras[q[pick].b]<=tRAS; end else begin cmd<=3'd4; open[q[pick].b]<=0; trp[q[pick].b]<=tRP; end end
    if (rv && rdy) q[fr] <= '{v:1'b1,w:rw,b:rb,r:rr,c:rc,age:'0}; end
endmodule
