module t_age_matrix(input clk,input [7:0] al,rq,output logic [7:0] g);
logic [7:0][7:0] m; always_ff @(posedge clk) for(int i=0;i<8;i++) for(int j=0;j<8;j++) if (al[i]) m[i][j]<=1; else if (al[j]) m[i][j]<=0; always_comb for(int i=0;i<8;i++) begin g[i]=rq[i]; for(int j=0;j<8;j++) if (rq[j]&&m[i][j]&&i!=j) g[i]=0; end
endmodule
