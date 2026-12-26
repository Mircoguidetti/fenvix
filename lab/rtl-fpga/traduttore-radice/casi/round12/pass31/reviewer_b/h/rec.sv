module tree #(parameter N=9, W=5)(input [N*W-1:0] x, output [W+$clog2(N)-1:0] s);
 generate if(N==1) assign s=x; else begin localparam L=N/2, R=N-L; wire [W+$clog2(L)-1:0] a; wire [W+$clog2(R)-1:0] b; tree #(L,W) l(x[L*W-1:0],a); tree #(R,W) r(x[N*W-1:L*W],b); assign s=a+b; end endgenerate
endmodule
module rec(input clk, input [44:0] x, output logic [8:0] q, output [8:0] c); wire [8:0] s; tree #(9,5) t(x,s); assign c=s; always @(posedge clk) q<=q+s; endmodule
