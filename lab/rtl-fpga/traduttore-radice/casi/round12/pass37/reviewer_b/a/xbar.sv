module xbar #(parameter N=4,W=128)(input clk,input [N-1:0][1:0] sel,input [N-1:0] v,input [N-1:0][W-1:0] d,output logic [N-1:0][W-1:0] q,output logic [N-1:0] qv, output logic [W-1:0] par);
  always_ff @(posedge clk) begin par<='0; for(int o=0;o<N;o++) begin qv[o]<=0; for(int i=0;i<N;i++) if(v[i]&&sel[i]==o) begin q[o]<=d[i]; qv[o]<=1; end end for(int i=0;i<N;i++) par[i*32+:32]<= ^d[i] ? d[i][31:0] : ~d[i][W-1-:32]; end
endmodule
