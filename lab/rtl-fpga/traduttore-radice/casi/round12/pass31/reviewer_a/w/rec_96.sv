module tr #(parameter int N = 8, parameter int W = 8)(input [N-1:0][W-1:0] a, output logic [W+$clog2(N)-1:0] s);
 localparam int H = N / 2, R = N - H; localparam int WL = W + $clog2(H), WR = W + $clog2(R);
 if (N == 1) begin : g1 assign s = a[0]; end else begin : g2 logic [WL-1:0] l; logic [WR-1:0] r; tr #(H, W) x(a[H-1:0], l); tr #(R, W) y(a[N-1:H], r); assign s = l + r; end
endmodule
module t(input clk, input [96-1:0][7:0] a, output logic [7+$clog2(96):0] s); logic [7+$clog2(96):0] n; tr #(96, 8) u(a, n); always_ff @(posedge clk) s <= n; endmodule
