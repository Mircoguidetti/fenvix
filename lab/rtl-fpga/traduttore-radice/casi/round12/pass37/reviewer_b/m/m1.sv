// time: 64 lane simd with 16 bit mult & adder tree in one module, sat
module m1 #(N=64)(input clk,input rst,input [N-1:0][7:0] a,w,input v,output logic signed [31:0] acc,output logic [N-1:0][7:0] r);
 logic signed [15:0] p[N]; logic signed [21:0] s[2*N];
 always_ff @(posedge clk) for(int i=0;i<N;i++) p[i]<=$signed(a[i])*$signed(w[i]);
 always_comb begin s[0]='0; for(int i=0;i<N;i++) s[N+i]=22'(p[i]); for(int i=N-1;i>0;i--) s[i]=s[2*i]+s[2*i+1]; end
 always_ff @(posedge clk) if(rst) acc<=0; else if(v) acc<=acc+s[1]; always_ff @(posedge clk) for(int i=0;i<N;i++) r[i]<=p[i]>127?8'd127:p[i]<-128?8'h80:p[i][7:0];
endmodule
