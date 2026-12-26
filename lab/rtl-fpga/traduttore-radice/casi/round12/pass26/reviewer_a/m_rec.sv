module tree #(parameter int N = 8)(input [N-1:0] a, output y); if (N == 1) assign y = a[0]; else begin wire l, r; tree #(N/2) u(a[N/2-1:0], l); tree #(N - N/2) w(a[N-1:N/2], r); assign y = l ^ r; end endmodule
module rec(input [12:0] a, output y); tree #(13) t(a, y); endmodule
