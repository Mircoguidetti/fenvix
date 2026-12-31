module addtree #(N=8, W=8)(input logic signed [N-1:0][W-1:0] x, output logic signed [W+$clog2(N)-1:0] y);
  if (N == 1) assign y = x[0]; else begin localparam H = N/2; logic signed [W+$clog2(H)-1:0] a; logic signed [W+$clog2(N-H)-1:0] b;
    addtree #(H, W) l(x[H-1:0], a); addtree #(N-H, W) r(x[N-1:H], b); assign y = a + b; end
endmodule
module t #(N=7)(input logic clk, input logic signed [N-1:0][7:0] a, b, input logic neg, output logic signed [31:0] y, output logic signed [18:0] s);
  logic signed [N-1:0][15:0] p; logic signed [18:0] t0;
  always_ff @(posedge clk) begin for (int i = 0; i < N; i++) p[i] <= $signed(a[i]) * $signed(b[i]); s <= t0; y <= neg ? y - t0 : y + t0; end
  addtree #(N, 16) u(p, t0);
endmodule
