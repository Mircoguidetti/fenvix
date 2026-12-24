module c(input a, output y); assign y = ~a; endmodule
module c21_implicit_net(input clk, input [3:0] a, output reg [3:0] q); c u(a[0], n); assign m = a + 1; always @(posedge clk) q <= {n, m, n + m};
endmodule
