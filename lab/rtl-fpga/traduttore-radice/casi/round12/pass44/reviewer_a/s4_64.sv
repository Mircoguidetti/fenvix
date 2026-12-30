// sparse compaction: pack the valid elements to the front (moving write index inside loop)
module s4 #(parameter N=64, W=16)(input clk, input [N-1:0] v, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [$clog2(N):0] cnt);
 logic [N-1:0][W-1:0] n; logic [$clog2(N):0] k;
 always_comb begin n='0; k='0; for (int i=0;i<N;i++) if (v[i]) begin n[k[$clog2(N)-1:0]] = d[i]; k = k+1; end end
 always_ff @(posedge clk) begin q<=n; cnt<=k; end
endmodule
