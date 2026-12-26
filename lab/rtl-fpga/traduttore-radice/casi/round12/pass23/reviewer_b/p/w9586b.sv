module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
int n; function automatic logic [7:0] f(input logic [7:0] x, inout int c); c=c+1; return x+c; endfunction always_comb begin logic [7:0] m[4]; n=0; m='{f(a,n),f(b,n),8'd3,f(a,n)}; y={m[0],m[1],m[2],m[3]}; y[63:32]=n; end assign r={32'd3,8'(a+1),8'(b+2),8'd3,8'(a+3)};

endmodule
