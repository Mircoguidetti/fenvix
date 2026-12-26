module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
int n; function automatic logic [7:0] f(input logic [7:0] x, inout int c); c=c+1; return x; endfunction always_comb begin logic [15:0] t; n=0; t={2{f(a,n)}}; y=t; y[31:16]=n; t=f(b,n)**2; y[47:32]=t; y[63:48]=n; end wire [15:0] bb=b*b; assign r={16'd2,bb,16'd1,a,a};

endmodule
