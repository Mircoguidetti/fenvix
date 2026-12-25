package p1; typedef struct packed { logic valid; logic [5:0] pd, ps1, ps2; logic r1, r2; logic [31:0] pc, imm; logic [6:0] op; logic [3:0] age; } iq_t; endpackage
module b1 import p1::*; #(parameter N=16, WB=4) (input clk, rst_n, input logic [1:0] in_v, input iq_t in_e [2], input logic [WB-1:0] wv, input logic [5:0] wtag [WB], input flush, output logic [1:0] iv, output iq_t ie [2], output logic full);
 iq_t q [N], n [N]; logic [N-1:0] rdy; logic [N-1:0] g0, g1; logic [4:0] cnt;
 always_comb begin for (int i=0;i<N;i++) begin n[i]=q[i]; for (int w=0;w<WB;w++) if (wv[w]) begin if (wtag[w]==q[i].ps1) n[i].r1=1'b1; if (wtag[w]==q[i].ps2) n[i].r2=1'b1; end rdy[i]=q[i].valid && n[i].r1 && n[i].r2; end end
 always_comb begin g0='0; g1='0; iv='0; ie[0]='0; ie[1]='0;
  for (int i=0;i<N;i++) if (rdy[i]) begin if (!iv[0]) begin iv[0]=1; g0[i]=1; ie[0]=n[i]; end else if (!iv[1]) begin iv[1]=1; g1[i]=1; ie[1]=n[i]; end end end
 always_comb begin cnt='0; for (int i=0;i<N;i++) cnt += 5'(q[i].valid); end
 assign full = cnt > 5'(N-2);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<N;i++) q[i] <= '0;
  else if (flush) for (int i=0;i<N;i++) q[i].valid <= 1'b0;
  else begin automatic int k = 0;
   for (int i=0;i<N;i++) begin q[i] <= n[i]; if (g0[i]|g1[i]) q[i].valid <= 1'b0; end
   if (!full) for (int s=0;s<2;s++) if (in_v[s]) begin automatic logic done = 0; for (int i=0;i<N;i++) if (!done && !q[i].valid && i>=k) begin q[i] <= in_e[s]; done=1; k=i+1; end end end
endmodule
