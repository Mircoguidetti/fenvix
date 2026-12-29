module t3 #(parameter N=256)(input clk, input signed [15:0] x, input cw, input [7:0] ca, input signed [15:0] cd, output logic signed [39:0] y); logic signed [15:0] h [N]; logic signed [15:0] c [N]; logic signed [39:0] s;
 always_ff @(posedge clk) begin h[0]<=x; for (int i=1;i<N;i++) h[i]<=h[i-1]; if (cw) c[ca]<=cd; y<=s; end always_comb begin s=0; for (int i=0;i<N;i++) s+=h[i]*c[i]; end endmodule
