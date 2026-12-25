module t_top(input clk,input [95:0] al,rq,output logic [95:0] g);
logic [95:0][95:0] m; always_ff @(posedge clk) for(int i=0;i<96;i++) for(int j=0;j<96;j++) if (al[i]) m[i][j]<=1; else if (al[j]) m[i][j]<=0; always_comb for(int i=0;i<96;i++) begin g[i]=rq[i]; for(int j=0;j<96;j++) if (rq[j]&&m[i][j]&&i!=j) g[i]=0; end
endmodule
