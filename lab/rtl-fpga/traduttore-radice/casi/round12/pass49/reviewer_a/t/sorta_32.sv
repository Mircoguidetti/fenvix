// odd-even merge sorter of 32 numbers, one always_comb for each comparator, a register at the end
module t #(parameter N=32, W=16) (input clk, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
 localparam L = $clog2(N), S = L*(L+1)/2; logic [W-1:0] st [S+1][N];
 for (genvar i=0;i<N;i++) assign st[0][i] = d[i];
 for (genvar p=0;p<L;p++) for (genvar k=0;k<=p;k++) begin : T localparam P = 1<<p, K = P>>k, I = p*(p+1)/2+k;
  for (genvar i=0;i<N;i++) begin : C
   localparam bit LOW = (i >= K%P) && (((i-(K%P))/K)%2==0) && (i+K<N) && (i/(2*P)==(i+K)/(2*P)); localparam bit HIGH = (i >= K) && (i-K >= K%P) && (((i-K-(K%P))/K)%2==0) && ((i-K)/(2*P)==i/(2*P));
   if (LOW) begin : X logic [W-1:0] o [2]; always_comb begin o[0] = st[I][i]; o[1] = st[I][i+K]; if (st[I][i] > st[I][i+K]) begin o[0] = st[I][i+K]; o[1] = st[I][i]; end end assign st[I+1][i] = o[0]; assign st[I+1][i+K] = o[1]; end
   else if (!HIGH) assign st[I+1][i] = st[I][i]; end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) q[i] <= st[S][i]; endmodule
