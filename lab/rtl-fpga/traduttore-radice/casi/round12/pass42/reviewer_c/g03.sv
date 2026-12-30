// t arst_n,srst_n clk=2
// multi-VC input buffer with linked list free pool, credit return with pipeline, unpacked struct registers, tasks
module t #(parameter int VC=4, D=16, W=32, localparam int A=$clog2(D), localparam int V=$clog2(VC)) (input logic clk, arst_n, srst_n, input logic iv, input logic [V-1:0] ivc, input logic [W-1:0] id, output logic ir, input logic [VC-1:0] pop, output logic [VC-1:0] ov, output logic [VC-1:0][W-1:0] od, output logic [A:0] fc);
 typedef struct packed { logic [A-1:0] h, t; logic [A:0] n; } ll_t; ll_t q [VC]; logic [A-1:0] nx [D]; logic [W-1:0] dat [D]; logic [A-1:0] fh, ft; logic [VC-1:0] rr, gp; logic po; logic [V-1:0] pv;
 function automatic logic [V-1:0] oh2b(input logic [VC-1:0] x); oh2b = '0; for (int i=0;i<VC;i++) oh2b |= x[i] ? V'(i) : '0; endfunction
 task automatic rst_all; for (int i=0;i<VC;i++) begin q[i].h <= '0; q[i].t <= '0; q[i].n <= '0; end for (int i=0;i<D;i++) nx[i] <= A'(i+1); fh <= '0; ft <= A'(D-1); fc <= (A+1)'(D); rr <= '1; endtask
 always_comb begin logic [2*VC-1:0] dbl; logic [VC-1:0] rq; for (int i=0;i<VC;i++) begin ov[i] = q[i].n != 0; od[i] = dat[q[i].h]; end rq = pop & ov; dbl = {rq, rq & rr}; dbl = dbl & -dbl; gp = dbl[VC-1:0] | dbl[2*VC-1:VC]; po = |rq; pv = oh2b(gp); end
 assign ir = fc != 0; wire push = iv & ir;
 always_ff @(posedge clk or negedge arst_n) if (!arst_n) rst_all(); else if (!srst_n) rst_all(); else begin
  if (push) begin dat[fh] <= id; if (q[ivc].n == 0 || (po && pv == ivc && q[ivc].n == 1)) q[ivc].h <= fh; else nx[q[ivc].t] <= fh; q[ivc].t <= fh; fh <= nx[fh]; end
  if (po) begin if (!(push && pv == ivc && q[pv].n == 1)) if (q[pv].n > 1) q[pv].h <= nx[q[pv].h]; nx[ft] <= q[pv].h; ft <= q[pv].h; rr <= ~((gp << 1) - 1'b1); if (fc == 0) fh <= q[pv].h; end
  fc <= fc - push + po; for (int i=0;i<VC;i++) q[i].n <= q[i].n + ((push && ivc == i) ? 1 : 0) - ((po && pv == i) ? 1 : 0); end
endmodule
