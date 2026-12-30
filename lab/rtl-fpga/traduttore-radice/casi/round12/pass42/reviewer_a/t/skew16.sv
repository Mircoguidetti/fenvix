module t(input clk,rst,en,ld,input signed [15:0][7:0] a,w,output logic signed [15:0][31:0] y);
typedef struct packed {logic signed [7:0] a; logic signed [7:0] w; logic signed [31:0] s; logic v;} pe_t; pe_t [15:0][15:0] q,d;
always_comb begin d=q; for(int i=0;i<16;i++) for(int j=0;j<16;j++) begin if(ld) d[i][j].w=i==0?w[j]:q[i==0?0:i-1][j].w; if(en) begin d[i][j].a=j==0?a[i]:q[i][j==0?0:j-1].a; d[i][j].s=(i==0?32'sd0:q[i==0?0:i-1][j].s)+q[i][j].a*q[i][j].w; d[i][j].v=1; end end end
always_ff @(posedge clk or posedge rst) if(rst) q<='0; else q<=d; always_comb for(int j=0;j<16;j++) y[j]=q[15][j].v?q[15][j].s:0; endmodule
