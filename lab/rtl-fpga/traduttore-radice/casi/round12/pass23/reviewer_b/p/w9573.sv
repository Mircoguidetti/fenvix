module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
int n; function automatic logic [7:0] f(input logic [7:0] x, inout int c); c=c+1; return x; endfunction always_comb begin n=0; y=0; y[7:0]=f(a,n)*2; y[15:8]=f(a,n)&8'h00; y[23:16]=f(a,n)|8'hff; y[31:24]=f(a,n)%1; y[47:32]=n; end always_comb begin r=0; r[7:0]=a*2; r[23:16]=255; r[47:32]=4; end

endmodule
