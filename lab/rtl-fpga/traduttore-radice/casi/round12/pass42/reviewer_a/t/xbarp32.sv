module t(input clk,input [31:0] v,input [31:0][7:0] s,input [31:0][31:0] d,output logic [31:0][31:0] y,output logic [31:0] o,output logic [31:0] g); logic [31:0][31:0] yy; logic [31:0] oo;
always_comb begin yy='0; oo='0; g='0; for(int i=0;i<32;i++) for(int k=0;k<32;k++) if(v[i]&&s[i]==k&&!oo[k]) begin oo[k]=1; yy[k]=d[i]; g[i]=1; end end always_ff @(posedge clk) begin y<=yy; o<=oo; end endmodule
