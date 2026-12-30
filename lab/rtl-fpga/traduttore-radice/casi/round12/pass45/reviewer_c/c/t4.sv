`ifndef N
`define N 64
`endif
// accumulator rows picked by a pointer that changes, lanes read again after they are written
module ra #(parameter N=`N,R=4)(input logic clk,rst_n,clr, input logic [$clog2(R)-1:0] p, input logic [N-1:0][15:0] x, input logic [N-1:0] v, output logic [N-1:0][31:0] o);
 logic [N-1:0][31:0] q [R], n [R]; always_comb begin n=q; for (int i=0;i<N;i++) begin if (v[i]) n[p][i]=n[p][i]+32'(x[i]); if (n[p][i][31]) n[p][i]=32'h7fffffff; if (clr) n[p][i]='0; end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) q<='{default:'0}; else q<=n; assign o=q[p]; endmodule
// the same as a clocked block with a flat row
module rb #(parameter N=`N,R=4)(input logic clk,clr, input logic [$clog2(R)-1:0] p, input logic [N-1:0][15:0] x, input logic [N-1:0] v, output logic [N*32-1:0] o);
 logic [N*32-1:0] q [R]; always_ff @(posedge clk) for (int i=0;i<N;i++) if (clr) q[p][i*32+:32]<='0; else if (v[i]) q[p][i*32+:32]<=q[p][i*32+:32]+32'(x[i]); assign o=q[p]; endmodule
// two rows at a time: swap and accumulate between pointers
module rc #(parameter N=`N,R=4)(input logic clk, input logic [$clog2(R)-1:0] a,b, input logic [N-1:0] m, input logic [N-1:0][7:0] x, output logic [N-1:0][7:0] o);
 logic [N-1:0][7:0] q [R]; always_ff @(posedge clk) begin automatic logic [N-1:0][7:0] n [R] = q; for (int i=0;i<N;i++) begin automatic logic [7:0] t; t=n[a][i]; if (m[i]) begin n[a][i]=n[b][i]^x[i]; n[b][i]=t; end else if (t>n[b][i]) n[b][i]=n[b][(i+1)%N]; end q<=n; end assign o=q[a]; endmodule
// fifo row being filled at two pointers, struct rows with valid bits, lane by lane compaction
module rd #(parameter N=`N,R=4)(input logic clk,rst_n, input logic [N-1:0] v, input logic [N-1:0][7:0] d, input logic pop, output logic [N-1:0][7:0] o, output logic ov);
 typedef struct packed {logic [N-1:0] v; logic [N-1:0][7:0] d;} r_t; r_t m [R], n [R]; localparam P=$clog2(R), L=$clog2(N); logic [P-1:0] w,r,wn; logic [L-1:0] c,cn;
 always_comb begin n=m; wn=w; cn=c; for (int i=0;i<N;i++) if (v[i]) begin n[wn].d[cn]=d[i]; n[wn].v[cn]=1'b1; if (&cn) wn=wn+1'b1; cn=cn+1'b1; end if (pop) n[r].v='0; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin m<='{default:'0}; w<=0; r<=0; c<=0; end else begin m<=n; w<=wn; c<=cn; if (pop) r<=r+1'b1; end assign o=m[r].d, ov=&m[r].v; endmodule
// line buffer window with a pointer that turns: newest row chosen modulo
module re #(parameter N=`N,R=3)(input logic clk, input logic [1:0] h, input logic [N-1:0][7:0] d, output logic [N-1:0][9:0] o);
 logic [N-1:0][7:0] l [R]; always_ff @(posedge clk) begin if (h<R) l[h]<=d; for (int i=0;i<N;i++) begin automatic logic [9:0] s='0; for (int k=0;k<R;k++) s+=10'(l[(h+k)%R][(i+k)%N]); o[i]<=s; end end endmodule
