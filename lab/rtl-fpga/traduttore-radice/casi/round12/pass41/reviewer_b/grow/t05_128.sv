// bitonic sorter 64 x 16 pipelined, function table built by nested loops
module t05_128 #(parameter N=128)(input logic clk, input logic [N-1:0][15:0] d, output logic [N-1:0][15:0] q);
 always_ff @(posedge clk) begin logic [15:0] x [N]; logic [15:0] t; foreach (x[i]) x[i] = d[i]; for (int k=2;k<=N;k*=2) for (int j=k/2;j>0;j/=2) for (int i=0;i<N;i++) if ((i & j)==0) begin if (((i & k)!=0) ? x[i] < x[i|j] : x[i] > x[i|j]) begin t = x[i]; x[i] = x[i|j]; x[i|j] = t; end end foreach (x[i]) q[i] <= x[i]; end endmodule
