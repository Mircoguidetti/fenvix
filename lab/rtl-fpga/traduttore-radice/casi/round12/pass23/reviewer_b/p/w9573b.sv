module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
int n; function automatic logic [7:0] f(input logic [7:0] x, inout int c); c=c+1; return x; endfunction always_comb begin n=0; y=0; y[7:0]={2{f(a,n)}}; y[31:8]={f(b,n)==f(a,n),f(b,n)[3:0]}; y[47:32]=n; end assign r=0;

endmodule
