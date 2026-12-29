module t(input clk, rst, input [7:0] x, input v, output logic [15:0] y [2], output logic [2:0][1:0][3:0] z, output logic ov); logic [7:0] w [3][4]; logic [1:0] ci; logic [1:0] ri; logic signed [15:0] acc; // sliding window 3x4
 always_ff @(posedge clk) if (rst) begin ci <= 0; ri <= 0; foreach (w[i, j]) w[i][j] <= '0; end else if (v) begin w[ri][ci] <= x; if (ci == 3) begin ci <= 0; ri <= ri == 2 ? 0 : ri + 1; end else ci++; end
 always_comb begin acc = 0; for (int i = 0; i < 3; i++) for (int j = 0; j < 4; j++) acc += (i - 1) * $signed({1'b0, w[i][j]}); for (int i = 0; i < 3; i++) begin z[i][0] = w[i][0][3:0]; z[i][1] = w[i][3][7 -: 4]; end end
 always_ff @(posedge clk) begin y[0] <= acc; y[1] <= acc < 0 ? -acc : acc; ov <= $signed(acc) > 700; end endmodule
