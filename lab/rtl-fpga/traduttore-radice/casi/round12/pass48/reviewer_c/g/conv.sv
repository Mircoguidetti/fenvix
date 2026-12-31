// 3x3 window over 16 channels, adder tree with parameterised recursion
module tree #(parameter N = 9, W = 16, O = W + $clog2(N)) (input logic signed [N-1:0][W-1:0] x, output logic signed [O-1:0] y);
  if (N == 1) begin : l assign y = O'($signed(x[0])); end else begin : n localparam H = N/2; logic signed [W+$clog2(H)-1:0] a; logic signed [W+$clog2(N-H)-1:0] b; tree #(H, W) u (.x(x[H-1:0]), .y(a)); tree #(N-H, W) v (.x(x[N-1:H]), .y(b)); assign y = O'(a) + O'(b); end
endmodule
module t #(parameter CI = 16, CO = 32, K = 3) (input logic clk, v, input logic signed [K-1:0][CI-1:0][7:0] col, input logic signed [CO-1:0][K*K*CI-1:0][7:0] k, output logic signed [CO-1:0][23:0] y);
  logic signed [K-1:0][K-1:0][CI-1:0][7:0] w; always_ff @(posedge clk) if (v) begin w[K-1:1] <= w[K-2:0]; w[0] <= col; end
  for (genvar o = 0; o < CO; o++) begin : g logic signed [K*K*CI-1:0][15:0] p; for (genvar i = 0; i < K*K*CI; i++) begin : m always_ff @(posedge clk) p[i] <= $signed(w[i/(K*CI)][(i/CI)%K][i%CI]) * $signed(k[o][i]); end
    logic signed [15+$clog2(K*K*CI):0] s; tree #(K*K*CI, 16) t (.x(p), .y(s)); always_ff @(posedge clk) y[o] <= 24'(s); end
endmodule
