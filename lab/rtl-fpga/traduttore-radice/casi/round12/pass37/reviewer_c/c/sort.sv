module topk #(parameter int N=8, K=3, W=8) (input logic clk, input logic signed [N-1:0][W-1:0] x, output logic [K-1:0][$clog2(N)-1:0] idx, output logic signed [W-1:0] v [K], output logic [$clog2(N*(2**W))-1:0] sum, output logic signed [W-1:0] mx);
  typedef struct packed {logic signed [W-1:0] v; logic [$clog2(N)-1:0] i;} e_t; e_t s [N];
  always_comb begin e_t t; for (int i=0;i<N;i++) begin s[i].v = x[i]; s[i].i = i; end
    for (int p=0;p<N;p++) for (int i=p%2;i<N-1;i+=2) if (s[i].v < s[i+1].v) begin t = s[i]; s[i] = s[i+1]; s[i+1] = t; end end
  always_ff @(posedge clk) begin for (int k=0;k<K;k++) begin idx[k] <= s[k].i; v[k] <= s[k].v; end sum <= '0; for (int i=0;i<N;i++) sum <= $bits(sum)'(tree[1]); end
  logic [15:0] tree [2*N]; logic signed [W-1:0] mt [2*N];
  for (genvar i=0;i<N;i++) begin assign tree[N+i]=16'(unsigned'(x[i])); assign mt[N+i]=x[i]; end
  for (genvar i=1;i<N;i++) begin assign tree[i]=tree[2*i]+tree[2*i+1]; assign mt[i]= mt[2*i] > mt[2*i+1] ? mt[2*i] : mt[2*i+1]; end
  assign mx = mt[1]; assign tree[0]='0; assign mt[0]='0;
endmodule
