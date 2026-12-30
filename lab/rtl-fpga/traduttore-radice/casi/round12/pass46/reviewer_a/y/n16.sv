module n16(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 logic [3:0][3:0] g; always_ff @(posedge clk) foreach (g[x]) foreach (g[x][y]) if (x == y) g[x][y] <= en; else g[x][y] <= g[y][x] ^ a[x + y]; assign q = g; assign o = {g[3], g[0]};
endmodule
