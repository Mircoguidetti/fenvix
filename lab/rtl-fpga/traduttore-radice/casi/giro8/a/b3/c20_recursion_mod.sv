module rc #(parameter N = 4)(input [N-1:0] a, output y); generate if (N == 1) assign y = a[0]; else begin wire l, h; rc #(N/2) u(a[N/2-1:0], l); rc #(N - N/2) v(a[N-1:N/2], h); assign y = l ^ h; end endgenerate endmodule
module c20_recursion_mod(input clk, input [6:0] a, output reg q); wire y; rc #(7) u(a, y); always @(posedge clk) q <= y;
endmodule
