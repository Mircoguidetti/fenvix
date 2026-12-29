module atree #(parameter N=8,W=8)(input clk, input signed [N-1:0][W-1:0] x, output signed [W+$clog2(N)-1:0] y);
 generate if (N==1) assign y=x[0]; else begin localparam L=N/2, H=N-L, CL=$clog2(L), CH=$clog2(H); wire signed [W+CL-1:0] a; wire signed [W+CH-1:0] b; reg signed [W+$clog2(N)-1:0] s;
  atree #(L,W) l(clk,x[L-1:0],a); atree #(H,W) h(clk,x[N-1:L],b); always @(posedge clk) s<=a+b; assign y=s; end endgenerate endmodule
module c13(input clk, input signed [12:0][5:0] x, output signed [9:0] y); atree #(13,6) t(clk,x,y); endmodule
