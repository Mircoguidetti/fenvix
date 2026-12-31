//C c05 clk=2
// recursive adder tree with pipeline and parameter types; signed growth; popcount; argmax recursion
module rtree #(parameter int N = 8, W = 8, parameter int OW = W + $clog2(N))(input clk, input logic signed [W-1:0] x [N], output logic signed [OW-1:0] s);
  if (N == 1) assign s = x[0];
  else begin : g localparam H = N/2; logic signed [W-1:0] a [H], b [N-H]; logic signed [W+$clog2(H)-1:0] sa; logic signed [W+$clog2(N-H)-1:0] sb;
    assign a = x[0:H-1], b = x[H:N-1]; rtree #(H, W) u(clk, a, sa); rtree #(N-H, W) v(clk, b, sb); always_ff @(posedge clk) s <= sa + sb; end
endmodule
module amax #(parameter int N = 8, W = 8)(input logic signed [N-1:0][W-1:0] x, output logic [$clog2(N)-1:0] i, output logic signed [W-1:0] m);
  if (N == 2) begin assign i = $signed(x[1]) > $signed(x[0]); assign m = i ? x[1] : x[0]; end
  else begin : g logic [1:0][$clog2(N)-2:0] j; logic signed [1:0][W-1:0] k; logic c; for (genvar h = 0; h < 2; h++) amax #(N/2, W) u(.x(x[h*N/2 +: N/2]), .i(j[h]), .m(k[h])); assign c = $signed(k[1]) > $signed(k[0]); assign i = {c, j[c]}; assign m = k[c]; end
endmodule
module c05 #(parameter N = 16, W = 8)(input clk, input logic signed [W-1:0] a [N], b [N], input logic signed [N-1:0][W-1:0] p, output logic signed [2*W+$clog2(N)-1:0] dot, output logic [$clog2(N)-1:0] am, output logic signed [W-1:0] mx);
  logic signed [2*W-1:0] m [N]; always_ff @(posedge clk) foreach (m[i]) m[i] <= a[i] * b[i];
  rtree #(N, 2*W) t(clk, m, dot); logic [$clog2(N)-1:0] ai; logic signed [W-1:0] mi; amax #(N, W) q(p, ai, mi); always_ff @(posedge clk) begin am <= ai; mx <= mi; end
endmodule
