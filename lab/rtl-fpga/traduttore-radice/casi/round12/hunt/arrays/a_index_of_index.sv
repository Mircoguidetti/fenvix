module a_index_of_index(input clk, input [2:0] i, d, output [2:0] o, p);
  logic [2:0] m [0:7];
  always_ff @(posedge clk) m[m[i]] <= d + m[d]; assign o = m[m[m[i]]]; assign p = m[i][m[d][1:0] == 3 ? 0 : m[d][1:0]];
endmodule
