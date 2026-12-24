//C clk=2
module q_3d(input clk, input we, input [1:0] a, b, c, input [7:0] d, output [7:0] q, output reg [7:0] s); logic [7:0] m [0:2][0:1][0:2]; always_ff @(posedge clk) if (we) m[a][b[0]][c] <= d; assign q = m[c][a[0]][b]; always_comb begin s = 0; foreach (m[i, j, k]) s ^= m[i][j][k]; end endmodule
