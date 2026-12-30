// arrays with odd ranges, ascending unpacked, generate downwards, minus indices, packed dims mixed
module asc (input logic clk, rst, input logic [0:3][7:0] a, input logic [7:0][0:3] b, input logic [1:0] i, input logic [2:0] j, output logic [0:3][7:0] q, output logic [3:0] n, output logic [7:0] s, output logic [15:8] h, output logic [4:1][3:0] w);
 logic [7:0] m [3:0]; logic [7:0] g [1:4]; logic signed [7:0] acc [-2:1];
 always_ff @(posedge clk) begin
  for (int k = 3; k >= 0; k--) m[k] <= a[3-k]; q <= {>>8{a}} ; q[i][j] <= b[j][i]; n <= b[j]; h[8 + j] <= a[i][j]; h[15] <= ^a;
  for (int k = -2; k <= 1; k++) if (rst) acc[k] <= '0; else acc[k] <= acc[k] + $signed(a[k+2]);
  w[i + 1] <= a[i][3:0]; w[1][3:2] <= b[0][1:2];
 end
 for (genvar k = 4; k > 0; k--) begin : gg assign g[k] = m[k-1] ^ (k > 1 ? g[k-1] : 8'h0); end
 assign s = g[4] + acc[-1] + acc[int'(i) - 2];
endmodule
