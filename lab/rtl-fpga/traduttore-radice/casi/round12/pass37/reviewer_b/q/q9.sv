// posit/log2 approx, fixed-point division Newton, real-free; int types; shortint, byte, casting signed'
module q9(input clk,input shortint a,input byte b,input int c,output shortint o,output byte p,output int q,output longint r,output bit s);
 always_ff @(posedge clk) begin o<=a*b; p<=byte'(a>>>4)+b; q<=c/(b==0?1:b)+(c%7); r<=longint'(a)*c-(b<<<20); s<=signed'(4'(a))<signed'(3'(b)); end
endmodule
