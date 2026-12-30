// softmax rst_n clk=2
module softmax #(parameter int N=8, IW=8, FW=16) (input logic clk, rst_n, start, input logic signed [IW-1:0] x [N], output logic busy, done, output logic [FW-1:0] y [N]);
 logic [FW-1:0] exp_t [0:255]; logic [15:0] rec_t [0:127];
 initial begin for (int i=0;i<256;i++) begin exp_t[i] = FW'((65535 * (256-i)) / (256 + 3*i)); end for (int i=0;i<128;i++) rec_t[i] = 16'((1<<22)/(128+i)); end
 typedef enum {IDLE, FMAX, EXPS, NORM, DIVS} st_e; st_e st, nx;
 logic [$clog2(N)-1:0] i; logic signed [IW-1:0] mx; logic [FW-1:0] ev [N]; logic [FW+$clog2(N)-1:0] sum; logic [4:0] sh; logic [15:0] rc; logic [IW-1:0] df; logic [35:0] pr;
 wire last = i == N-1;
 always_comb begin nx = st; case (st) IDLE: if (start) nx=FMAX; FMAX: if (last) nx=EXPS; EXPS: if (last) nx=NORM; NORM: nx=DIVS; DIVS: if (last) nx=IDLE; endcase end
 assign df = IW'(mx - x[i]);
 always_comb begin sh='0; for (int k=0;k<FW+$clog2(N);k++) if (sum[k]) sh = 5'(k); end
 wire [FW+$clog2(N)-1:0] sn = sum << (5'(FW+$clog2(N)-1) - sh);
 assign pr = ev[i] * rc;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st<=IDLE; i<='0; mx<='0; sum<='0; rc<='0; done<=1'b0; foreach(ev[k]) ev[k]<='0; for (int k=0;k<N;k++) y[k]<='0; end else begin
  st<=nx; done<=1'b0; unique0 case (st) IDLE: begin i<='0; mx<={1'b1,{(IW-1){1'b0}}}; sum<='0; end
   FMAX: begin if (x[i]>mx) mx<=x[i]; i<=last?'0:i+1'b1; end EXPS: begin ev[i]<=exp_t[df]; sum<=sum+exp_t[df]; i<=last?'0:i+1'b1; end
   NORM: rc<=rec_t[sn[FW+$clog2(N)-2 -: 7]]; DIVS: begin y[i]<=pr[sh +: FW]; i<=last?'0:i+1; done<=last; end endcase end
 assign busy = st != IDLE;
endmodule
