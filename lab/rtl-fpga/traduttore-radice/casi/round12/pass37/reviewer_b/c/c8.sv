// systolic with weight shift load, unpacked 3D, signed/unsigned mode
module c8 #(R=2,C=3)(input clk,rst,input ld,input sg,input [C-1:0][7:0] wi,input [R-1:0][7:0] ai,output logic signed [23:0] po[C],output logic vld[R][C]);
 logic [7:0] w[R][C]; logic signed [8:0] a[R][C+1]; logic signed [23:0] p[R+1][C];
 always_comb begin for(int c=0;c<C;c++) p[0][c]='0; for(int r=0;r<R;r++) a[r][0]={sg&ai[r][7],ai[r]}; end
 for(genvar r=0;r<R;r++) for(genvar c=0;c<C;c++) always_ff @(posedge clk) if(rst) begin a[r][c+1]<=0; p[r+1][c]<=0; vld[r][c]<=0; end else begin if(ld) w[r][c]<= r==0?wi[c]:w[r-(r>0)][c]; a[r][c+1]<=a[r][c]; p[r+1][c]<=p[r][c]+a[r][c]*$signed({sg&w[r][c][7],w[r][c]}); vld[r][c]<=!ld; end
 assign po=p[R];
endmodule
