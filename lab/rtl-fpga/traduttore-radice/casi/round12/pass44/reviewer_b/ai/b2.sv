module b2 #(parameter N=16)(input clk, rst, flush, input [3:0] al, input [3:0][15:0] apc, input [3:0] wbv, input [3:0][$clog2(N)-1:0] wbi, input [3:0][31:0] wbd, output logic [3:0] rv, output logic [3:0][31:0] rd, output logic full, output logic [$clog2(N)-1:0] tl);
 typedef struct packed {logic v; logic done; logic exc; logic [15:0] pc; logic [31:0] d;} e_t; e_t [N-1:0] q, n; logic [$clog2(N)-1:0] h, hn, t, tn; logic [$clog2(N):0] c, cn;
 always_comb begin n=q; hn=h; tn=t; cn=c; rv='0; rd='0;
  for (int i=0;i<4;i++) if (wbv[i]) begin n[wbi[i]].done=1'b1; n[wbi[i]].d=wbd[i]; end
  for (int i=0;i<4;i++) begin if (!(q[h+$clog2(N)'(i)].v && q[h+$clog2(N)'(i)].done)) break; rv[i]=1; rd[i]=q[h+$clog2(N)'(i)].d; n[h+$clog2(N)'(i)].v=0; hn=hn+1; cn=cn-1; end
  if (!full) for (int i=0;i<4;i++) if (al[i]) begin n[tn]='{v:1,done:0,exc:0,pc:apc[i],d:'0}; tn=tn+1; cn=cn+1; end
  if (flush) begin for (int i=0;i<N;i++) n[i].v=0; hn='0; tn='0; cn='0; end end
 assign full = c > N-4; assign tl=t;
 always_ff @(posedge clk) if (rst) begin q<='0; h<='0; t<='0; c<='0; end else begin q<=n; h<=hn; t<=tn; c<=cn; end
endmodule
