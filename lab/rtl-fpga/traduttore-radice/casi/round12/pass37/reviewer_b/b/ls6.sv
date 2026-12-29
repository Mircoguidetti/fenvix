// simd vector register file with masks, 512 bits, slides, reductions
module ls6(input clk,input [2:0] op,input [1:0] vd,vs,vt,input [15:0] mask,input [3:0] sl,input ld,input [511:0] di,output logic [511:0] vo,output logic [31:0] red);
 logic [15:0][31:0] v[4]; logic [15:0][31:0] a,b,r;
 always_comb begin a=v[vs]; b=v[vt]; r='0; for(int i=0;i<16;i++) unique case(op) 0:r[i]=a[i]+b[i]; 1:r[i]=a[i]-b[i]; 2:r[i]=$signed(a[i])<$signed(b[i])?a[i]:b[i]; 3:r[i]=a[(i+sl)%16]; 4:r[i]=i+sl<16?a[i+sl]:'0; 5:r[i]=a[i]<<b[i][4:0]; 6:r[i]=$signed(a[i])>>>b[i][4:0]; 7:r[i]={a[i][15:0]*b[i][15:0]}; endcase end
 always_ff @(posedge clk) begin for(int i=0;i<16;i++) if(mask[i]) v[vd][i]<=ld?di[32*i+:32]:r[i]; begin logic [31:0] t; t=0; for(int i=0;i<16;i++) t^=a[i]; red<=t; end end
 assign vo=v[vs];
endmodule
