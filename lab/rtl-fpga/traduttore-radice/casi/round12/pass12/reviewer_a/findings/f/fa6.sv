module fa6(input clk, input [7:0] a, input [2:0] s, output logic [7:0] y, output [7:0] z, output logic [15:0] w);
 logic [7:0] m [2][3]; always_ff @(posedge clk) begin foreach (m[i,j]) m[i][j] <= (i*3+j == s) ? a : m[i][j] + 1; y <= m[s[0]][s[2:1]]; end
 assign z = m[1][2] - m[0][1]; always_comb begin w = '0; foreach (m[i]) foreach (m[i][j]) w += m[i][j]; end
endmodule
