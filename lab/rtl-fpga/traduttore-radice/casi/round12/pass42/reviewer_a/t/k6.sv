module t(input clk,en,ld,input signed [8:0][7:0] a,w,output logic [7:0] y); typedef struct packed {logic signed [7:0] a; logic signed [7:0] w; logic signed [31:0] s; logic v;} pe_t; pe_t [8:0][8:0] q,d;
always_comb begin d=q; for(int i=0;i<9;i++) for(int j=0;j<9;j++) begin if(en) d[i][j].s=(i==0?32'sd0:q[i==0?0:i-1][j].s)+q[i][j].a*q[i][j].w; end end
always_ff @(posedge clk) q<=d; assign y=q[8][8].s[7:0]^q[8][8].a^q[8][8].w; endmodule
