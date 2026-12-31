module pe #(W=8, A=24)(input logic clk, rst_n, input logic load, valid, input logic signed [W-1:0] x, w_in, input logic signed [A-1:0] ps_in, output logic signed [W-1:0] x_q, w_q, output logic signed [A-1:0] ps_q);
  logic signed [W-1:0] w, w_sh;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {w, w_sh, x_q, ps_q} <= '0; end else begin
    if (load) w_sh <= w_in; else w <= w_sh;
    if (valid) begin x_q <= x; ps_q <= ps_in + A'(x * w); end end
  assign w_q = w_sh;
endmodule
module requant #(A=24, W=8)(input logic signed [A-1:0] v, input logic [15:0] mult, input logic [4:0] sh, input logic signed [W-1:0] zp, output logic signed [W-1:0] y);
  logic signed [A+16:0] p; logic signed [A+16:0] r; logic signed [A+17:0] z;
  localparam signed [A+17:0] MAXV = (1 <<< (W-1)) - 1, MINV = -(1 <<< (W-1));
  always_comb begin p = v * $signed({1'b0, mult}); r = sh == 0 ? p : (p + (41'sd1 <<< (sh - 1))) >>> sh; z = r + zp;
    if (z > MAXV) y = MAXV[W-1:0]; else if (z < MINV) y = MINV[W-1:0]; else y = z[W-1:0]; end
endmodule
module t #(R=3, C=3, W=8, A=24)(input logic clk, rst_n, load, valid, input logic signed [W-1:0] x [R], w [C], input logic [15:0] mult, input logic [4:0] sh, input logic signed [W-1:0] zp, output logic signed [W-1:0] y [C]);
  wire signed [W-1:0] xh [R][C+1]; wire signed [W-1:0] wv [R+1][C]; wire signed [A-1:0] pv [R+1][C];
  for (genvar r = 0; r < R; r++) begin : gr assign xh[r][0] = x[r]; for (genvar c = 0; c < C; c++) begin : gc
    pe #(W, A) u(.clk, .rst_n, .load, .valid, .x(xh[r][c]), .w_in(wv[r][c]), .ps_in(pv[r][c]), .x_q(xh[r][c+1]), .w_q(wv[r+1][c]), .ps_q(pv[r+1][c])); end end
  for (genvar c = 0; c < C; c++) begin assign wv[0][c] = w[c]; assign pv[0][c] = 0; logic signed [W-1:0] yy; requant #(A, W) q(pv[R][c], mult, sh, zp, yy); always_ff @(posedge clk) y[c] <= yy; end
endmodule
