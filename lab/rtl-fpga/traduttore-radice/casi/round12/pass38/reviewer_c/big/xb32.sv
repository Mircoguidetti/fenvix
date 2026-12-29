module xb32 #(parameter N=32, W=64)(input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0][$clog2(N)-1:0] s, input logic [N-1:0] v, output logic [N-1:0][W-1:0] q, output logic [N-1:0] qv);
  for (genvar i=0;i<N;i++) always_ff @(posedge clk) begin q[i] <= d[s[i]]; qv[i] <= v[s[i]]; end
endmodule
