module y2(input clk,rst,input [63:0] d,input [7:0] e,input [2:0] s,output logic [63:0] q,output logic [7:0] par,output logic [63:0] n);
 always_comb begin n=q; for(int i=0;i<8;i++) begin if(e[i]) n[i*8+:8]=d[i*8+:8]; else if(s==i) n[i*8+:8]=n[(i*8+8)%64+:8]; n[i*8]=^n[i*8+1+:7]; end for(int i=7;i>=0;i--) begin par[i]=n[i*8]; n[i*8+7]=par[i]|n[(i*8+15)%64]; end n[s*8+:4]=n[s*8+4+:4]; n[63]=n[0]; end
 always_ff @(posedge clk) begin if(rst) q<='0; else begin q<=n; q[3:0]<=q[7:4]; for(int i=2;i<6;i++) if(e[i]) q[i*8+:2]<=q[i*8+2+:2]; q[s]<=1; q[62]<=0; end end
endmodule
