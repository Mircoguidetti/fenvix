// divide/mod serial, signed and unsigned with widths
module c4(input clk,input start,input signed [15:0] a,input signed [7:0] b,output logic signed [15:0] q,output logic signed [7:0] r,output logic [15:0] uq,output logic [4:0] n,output logic [15:0] s,output logic signed [15:0] dq);
 logic [16:0] rem; logic [15:0] dv; 
 always_ff @(posedge clk) begin q<= b==0?-1:a/b; r<= b==0?a[7:0]:8'(a%b); uq<= $unsigned(a)/(8'(b)|8'd1); dq <= (a*b)/16'sd7;
  if(start) begin n<=16; rem<=0; dv<=a; s<=0; end else if(n!=0) begin n<=n-1; {rem,dv}<={rem[15:0],dv,1'b0}; if({rem[15:0],dv[15]}>=17'(8'(b))) begin rem<={rem[15:0],dv[15]}-17'(8'(b)); s<={s[14:0],1'b1}; end else s<={s[14:0],1'b0}; end end
endmodule
