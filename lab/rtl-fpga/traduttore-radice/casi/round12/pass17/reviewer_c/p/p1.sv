module pc #(parameter N = 16)(input [N-1:0] x, output [$clog2(N):0] y); generate if (N == 1) assign y = x; else begin wire [$clog2(N/2):0] a, b; pc #(N/2) l(x[N/2-1:0], a); pc #(N-N/2) h(x[N-1:N/2], b); assign y = a + b; end endgenerate endmodule
module t(input [15:0] x, output [4:0] y); pc u(x, y); endmodule
