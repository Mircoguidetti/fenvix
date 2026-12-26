module tr #(parameter int N = 8)(input [N-1:0] a, output y); if (N == 1) assign y = a[0]; else begin wire l, r; tr #(N/2) u(a[N/2-1:0], l); tr #(N - N/2) w(a[N:N/2+1], r); assign y = l ^ r; end endmodule
module rec2(input [12:0] a, output y); tr #(13) t(a, y); endmodule
