// top=top clocks=clk=2
module rr #(N=5)(input clk, rst, input [N-1:0] req, input adv, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] idx, output any);
 logic [N-1:0] mask; wire [2*N-1:0] d = {req, req & ~mask}; wire [2*N-1:0] g = d & ~(d - 1'b1); 
 assign gnt = g[N-1:0] | g[2*N-1:N], any=|req;
 always_comb begin idx='0; foreach (gnt[i]) if (gnt[i]) idx |= $bits(idx)'(i); end
 always @(posedge clk, posedge rst) if (rst) mask<='0; else if (adv & any) begin for (int i=0;i<N;i++) mask[i] <= (i <= idx); end
endmodule
module wrr #(N=4, W=3)(input clk, rst, input [N-1:0] req, input [N-1:0][W-1:0] weight, output logic [N-1:0] gnt);
 logic [N-1:0][W-1:0] cr; logic [N-1:0] el; logic [1:0] ptr; logic found; logic [1:0] sel;
 always_comb begin found=0; sel=ptr; gnt='0; for (int i=0;i<N;i++) el[i]=req[i] && cr[i]!=0;
  for (int o=0;o<N;o++) begin automatic int j = (ptr+o)%N; if (!found && el[j]) begin found=1; sel=j[1:0]; end end if (found) gnt[sel]=1; end
 always_ff @(posedge clk) if (rst) begin cr<=weight; ptr<=0; end else if (!found) cr<=weight; else begin cr[sel]<=cr[sel]-1; if (cr[sel]==1) ptr<=sel+1; else ptr<=sel; end
endmodule
module lrumat #(N=4)(input clk, rst, input v, input [1:0] way, output logic [N-1:0] lru);
 logic [N-1:0][N-1:0] m; always_ff @(posedge clk) if (rst) begin for (int i=0;i<N;i++) for (int j=0;j<N;j++) m[i][j]<= j>i; end else if (v) begin m[way]<='1; for (int i=0;i<N;i++) m[i][way]<=1'b0; end
 for (genvar i=0;i<N;i++) assign lru[i] = m[i]=='0;
endmodule
module top(input clk, rst, adv, input [4:0] rq, input [3:0] rq2, input [3:0][2:0] w, input [1:0] way, output [4:0] g, output [2:0] ix, output a, output [3:0] g2, l);
 rr #(5) u(clk,rst,rq,adv,g,ix,a); wrr v(clk,rst,rq2,w,g2); lrumat x(.clk,.rst,.v(adv),.way,.lru(l));
endmodule
