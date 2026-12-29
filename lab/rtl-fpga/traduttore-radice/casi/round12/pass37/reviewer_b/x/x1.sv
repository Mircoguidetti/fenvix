module x1(input clk,input signed [99:0] a,b,input [99:0] s,input [6:0] k,output logic signed [99:0] q,r,output logic [99:0] uq,ur,sh,output logic signed [199:0] p,output logic signed [99:0] sr,output logic [99:0] pw,output logic x);
 always_ff @(posedge clk) begin q<=a/b; r<=a%b; uq<=$unsigned(a)/s; ur<=s%$unsigned(b); sh<=a<<s; p<=a*b; sr<=a>>>s[70:0]; pw<=s[7:0]**k[2:0]; x<=a<-b; end
endmodule
