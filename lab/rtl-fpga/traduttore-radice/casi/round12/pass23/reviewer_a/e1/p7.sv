//# p7
module t(input clk, input [7:0] a, output int o, output int p); function automatic int f(input int x); static int n = 5; n = n + x; return n; endfunction always_ff @(posedge clk) begin o <= f(int'(a[1:0])); end always_ff @(posedge clk) begin static int k = 3; k += a; p <= k; end endmodule
