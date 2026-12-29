// CAM/TLB 128 entry with lru tree and 256 fifos counters by id
module n2 #(parameter N=128)(input clk, rst, input [35:0] va, input lk, fill, input [6:0] ix, input [27:0] pa, output logic hit, output logic [27:0] po, output logic [6:0] vic, input [7:0] cid, input inc,dec, output logic [5:0] cq, output logic anyf);
 logic [35:0] tg [N]; logic [27:0] pp [N]; logic [N-1:0] v, h; logic [N-2:0] pl; logic [5:0] ct [256];
 always_comb begin for (int i=0;i<N;i++) h[i]=v[i]&&tg[i]==va; hit=|h; po='0; for (int i=0;i<N;i++) if (h[i]) po|=pp[i]; begin int n; n=0; vic='0; for (int l=0;l<7;l++) begin vic[6-l]=pl[n]; n=2*n+1+int'(pl[n]); end end end
 always_ff @(posedge clk) if (rst) begin v<='0; pl<='0; end else begin if (fill) begin v[ix]<=1; tg[ix]<=va; pp[ix]<=pa; end if (lk&&hit) for (int i=0;i<N;i++) if (h[i]) for (int l=0;l<7;l++) pl[(1<<l)-1+(i>>(7-l))]<=~i[6-l]; end
 always_ff @(posedge clk) if (rst) for (int i=0;i<256;i++) ct[i]<='0; else if (inc^dec) ct[cid]<=inc?ct[cid]+1:ct[cid]-1; assign cq=ct[cid]; always_comb begin anyf=0; for (int i=0;i<256;i++) anyf|=&ct[i]; end
endmodule
