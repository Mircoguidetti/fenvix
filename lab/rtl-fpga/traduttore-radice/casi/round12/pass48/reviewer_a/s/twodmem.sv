
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [7:0] m [4][64]; always_ff @(posedge clk) begin if (en) m[i[1:0]][a[5:0]] <= b[7:0]; for (int k = 0; k < 4; k++) y[8*k +: 8] <= m[k][b[5:0]]; end
endmodule
