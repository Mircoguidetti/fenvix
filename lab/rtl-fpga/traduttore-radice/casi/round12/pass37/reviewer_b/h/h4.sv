// long arithmetic: 128-bit accumulators, 64x64 mult, carry-save, comparisons of wide, abs
module h4(input clk,input signed [63:0] a,b,input [127:0] c,input s,output logic signed [127:0] p,output logic [128:0] t,output logic lt,output logic [63:0] ab,output logic [127:0] cs,cy,output logic [6:0] lz);
 always_ff @(posedge clk) begin p<=s?a*b:$unsigned(a)*$unsigned(b); t<={1'b0,c}+{1'b0,p}+s; lt<=$signed(c)<p; ab<=a<0?-a:a; cs<=c^p^t[127:0]; cy<={((c&p)|(c&t[127:0])|(p&t[127:0])),1'b0}; lz<=0; for(int i=0;i<128;i++) if(c[i]) lz<=7'(127-i); end
endmodule
