module tr #(parameter N=8)(input [N-1:0] a, output o); if (N==1) assign o = a[0]; else begin wire x,y; tr #(N/2) l(a[N/2-1:0],x); tr #(N-N/2) h(a[N-1:N/2],y); assign o = x ^ ~y; end endmodule
module t(input clk, input [12:0] a, output logic y); wire o; tr #(13) u(a,o); always_ff @(posedge clk) y <= o; endmodule
