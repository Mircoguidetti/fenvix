// bitonic sort of (key,idx) with functions and generate; top-k
module bitonic #(parameter N=16,W=12)(input clk, input [N-1:0][W-1:0] k, input v, output logic [N-1:0][W-1:0] o, output logic [N-1:0][3:0] ix, output logic vo);
 typedef struct packed {logic [W-1:0] k; logic [3:0] i;} t; localparam LG=$clog2(N); t s [LG*(LG+1)/2+1][N]; logic [LG*(LG+1)/2:0] vp;
 always_comb for (int i=0;i<N;i++) s[0][i]='{k[i],4'(i)};
 for (genvar p=0;p<LG;p++) for (genvar q=0;q<=p;q++) begin localparam int S=p*(p+1)/2+q, D=1<<(p-q);
  for (genvar i=0;i<N;i++) if ((i & D)==0) begin wire up=((i>>(p+1))&1)==0; wire t x=s[S][i], y=s[S][i+D]; wire sw = up ? x.k>y.k : x.k<y.k;
   always_ff @(posedge clk) {s[S+1][i],s[S+1][i+D]} <= sw?{y,x}:{x,y}; end end
 assign vp[0]=v; always_ff @(posedge clk) vp[LG*(LG+1)/2:1]<=vp[LG*(LG+1)/2-1:0]; assign vo=vp[LG*(LG+1)/2];
 always_comb for (int i=0;i<N;i++) {o[i],ix[i]}=s[LG*(LG+1)/2][i];
endmodule
