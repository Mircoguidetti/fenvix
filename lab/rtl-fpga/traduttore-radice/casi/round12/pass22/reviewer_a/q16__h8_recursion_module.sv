// h8 recursion module
module r #(parameter N=8)(input [N-1:0] d, output o); if (N == 1) assign o = d; else begin wire x, y; r #(N/2) l(d[N/2-1:0], x); r #(N-N/2) k(d[N-1:N/2], y); assign o = x ^ y; end endmodule
module t(input [7:0] a, output g, h); r #(7) u(a[6:0], g); assign h = ^a[6:0]; endmodule
