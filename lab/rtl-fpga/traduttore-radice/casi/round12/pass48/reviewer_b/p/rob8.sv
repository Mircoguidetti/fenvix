`ifndef N
`define N 8
`endif
// reorder buffer, unpacked struct-of-arrays, 4 dispatch / 4 complete / 4 commit, flush, = in clocked process
module t #(parameter N=`N, W=4, L=$clog2(N))(input logic clk, rst, flush, input logic [L-1:0] ftag, input logic [W-1:0] dv, input logic [W-1:0][5:0] drd, input logic [W-1:0][15:0] dpc, input logic [W-1:0] cv, cex, input logic [W-1:0][L-1:0] ctag, input logic [W-1:0][31:0] cdat, output logic [W-1:0] rv, output logic [W-1:0][5:0] rrd, output logic [W-1:0][31:0] rdat, output logic [15:0] epc, output logic exc, output logic [L:0] cnt);
  logic valid[N], donev[N], ex[N]; logic [5:0] rd[N]; logic [15:0] pc[N]; logic [31:0] dat[N]; logic [L-1:0] hd, tl; logic stop;
  always_ff @(posedge clk) if (rst) begin for (int i=0;i<N;i++) begin valid[i]=0; donev[i]=0; ex[i]=0; end hd=0; tl=0; cnt=0; rv<=0; exc<=0; end else begin
    for (int p=0;p<W;p++) if (cv[p] && valid[ctag[p]]) begin donev[ctag[p]] = 1; ex[ctag[p]] = cex[p]; dat[ctag[p]] = cdat[p]; end
    rv <= '0; exc <= 0; stop = 0;
    for (int p=0;p<W;p++) if (!stop) begin if (!(valid[hd] && donev[hd])) stop = 1; else if (ex[hd]) begin exc <= 1; epc <= pc[hd]; stop = 1; for (int i=0;i<N;i++) valid[i] = 0; tl = hd; cnt = 0; end
        else begin rv[p] <= 1; rrd[p] <= rd[hd]; rdat[p] <= dat[hd]; valid[hd] = 0; donev[hd] = 0; hd = hd + 1; cnt = cnt - 1; end end
    if (flush) begin for (int i=0;i<N;i++) begin automatic logic [L-1:0] k = tl - L'(i) - 1; if (k == ftag) break; if (valid[k]) begin valid[k] = 0; donev[k]=0; cnt = cnt - 1; end end tl = ftag + 1; end
    for (int p=0;p<W;p++) if (dv[p] && cnt < N) begin valid[tl]=1; donev[tl]=0; ex[tl]=0; rd[tl]=drd[p]; pc[tl]=dpc[p]; tl=tl+1; cnt=cnt+1; end end
endmodule
