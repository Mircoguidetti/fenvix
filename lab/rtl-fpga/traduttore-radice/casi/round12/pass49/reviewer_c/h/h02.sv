//C h02 clk=2
// signed fixed point: complex multiplier, CORDIC, FFT butterfly with rounding, saturating accumulators
module h02 #(parameter W = 16, K = 6)(input clk, rst_n, input signed [W-1:0] ar, ai, br, bi, wr, wi, input signed [W-1:0] ang, output logic signed [W-1:0] xr, xi, yr, yi, output logic signed [W-1:0] c, s, output logic signed [W+7:0] acc, output logic sat);
  logic signed [2*W:0] pr, pi; logic signed [W:0] tr, ti;
  always_ff @(posedge clk) begin pr <= br * wr - bi * wi; pi <= br * wi + bi * wr; tr <= (W+1)'((pr + (1 <<< (W-2))) >>> (W-1)); ti <= (W+1)'((pi + (1 <<< (W-2))) >>> (W-1));
    xr <= W'((ar + tr + 1) >>> 1); xi <= W'((ai + ti + 1) >>> 1); yr <= W'((ar - tr + 1) >>> 1); yi <= W'((ai - ti + 1) >>> 1); end
  logic signed [W-1:0] x [K+1], y [K+1], z [K+1]; localparam logic signed [W-1:0] AT [K] = '{8192, 4836, 2555, 1297, 651, 326};
  assign x[0] = 16'sd9949, y[0] = '0, z[0] = ang; assign c = x[K], s = y[K];
  for (genvar i = 0; i < K; i++) begin : g always_ff @(posedge clk) if (z[i] >= 0) begin x[i+1] <= x[i] - (y[i] >>> i); y[i+1] <= y[i] + (x[i] >>> i); z[i+1] <= z[i] - AT[i]; end else begin x[i+1] <= x[i] + (y[i] >>> i); y[i+1] <= y[i] - (x[i] >>> i); z[i+1] <= z[i] + AT[i]; end end
  logic signed [W+8:0] n; assign n = acc + 32'(xr * yr >>> 8); localparam signed [W+7:0] MX = {1'b0, {(W+7){1'b1}}}, MN = ~MX;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc <= 0; sat <= 0; end else if (n > MX) begin acc <= MX; sat <= 1; end else if (n < MN) begin acc <= MN; sat <= 1; end else acc <= n[W+7:0];
endmodule
