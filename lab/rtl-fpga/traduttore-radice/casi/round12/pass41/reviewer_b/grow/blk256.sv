module blk256(input clk, input [255:0] m,k, input [7:0] a, input [15:0] r, output logic [7:0] y); logic [7:0] q[256], t[256]; always_comb begin for(int i=0;i<256;i++) t[i]=q[i]; for(int i=0;i<256;i++) if(m[i]) t[i]= i==0 ? a : t[i-1]+a; else if(k[i]) begin t[i]=0; end for(int i=255;i>0;i--) if(m[i]) begin if (k[i]) t[i]=t[i]^t[i-1]; end end always_ff @(posedge clk) q<=t; assign y=q[r];
endmodule
