//C c03 clk=2
// line buffer + 3x3 conv, wrap, with circular rows, unpacked arrays through ports, streaming
module win #(parameter W = 16, P = 8)(input clk, en, input [P-1:0] px, input [$clog2(W)-1:0] x, output logic [P-1:0] w [3][3]);
  logic [P-1:0] lb [2][W];
  always_ff @(posedge clk) if (en) begin
    lb[0][x] <= px; lb[1][x] <= lb[0][x];
    for (int r = 0; r < 3; r++) begin for (int c = 0; c < 2; c++) w[r][c] <= w[r][c+1]; end
    w[2][2] <= px; w[1][2] <= lb[0][x]; w[0][2] <= lb[1][x];
  end
endmodule
module c03 #(parameter W = 16, P = 8, K = 4)(input clk, rst_n, en, input [P-1:0] px, input signed [K-1:0][8:0][7:0] ker, input [K-1:0][3:0] sh, output logic [K-1:0][P-1:0] o, output logic [K*P-1:0] rev, output logic v);
  logic [$clog2(W)-1:0] x; logic [7:0] y; logic [P-1:0] w [3][3]; win #(W, P) u(.*);
  logic signed [21:0] s [K]; logic [2:0] vd;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x <= 0; y <= 0; vd <= 0; end else begin if (en) begin x <= x + 1; if (&x) y <= y + 1; end vd <= {vd[1:0], en & y > 1 & x > 1}; end
  always_ff @(posedge clk) for (int k = 0; k < K; k++) begin
    automatic logic signed [21:0] t = 0;
    foreach (w[r,c]) t += $signed(ker[k][3*r+c]) * $signed({1'b0, w[r][c]});
    s[k] <= t;
    o[k] <= (s[k] >>> sh[k]) < 0 ? '0 : (s[k] >>> sh[k]) > 2**P-1 ? '1 : P'(s[k] >>> sh[k]);
  end
  assign rev = {<<P{o}}; assign v = vd[2];
endmodule
