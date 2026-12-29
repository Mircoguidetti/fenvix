
module x2(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] m [4][2]; always_ff @(posedge clk) begin m[i][j[0]] <= a; if (rst) foreach (m[x, y]) m[x][y] <= 8'(x * y); end assign q = m[j][i[0]]; assign r = {m[0][0], m[1][1], m[2][0], m[3][1]};
endmodule
