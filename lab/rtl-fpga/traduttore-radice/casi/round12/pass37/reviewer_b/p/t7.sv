// dot product written as a chain with generate, unpacked array
module t7 #(N=8)(input clk,input [N-1:0][7:0] a,w,output logic signed [19:0] s);
 wire signed [19:0] p[0:N]; assign p[0]='0; for(genvar i=0;i<N;i++) begin:g wire signed [15:0] m=$signed(a[i])*$signed(w[i]); assign p[i+1]=p[i]+20'(m); end always_ff @(posedge clk) s<=p[N];
endmodule
