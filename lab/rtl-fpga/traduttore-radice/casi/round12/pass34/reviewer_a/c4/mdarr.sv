module t(input clk, we, input [1:0] i, input [2:0] j, input [1:0] k, input [3:0] d, output logic [3:0] q, output logic [31:0] row);
 logic [7:0][3:0] m [0:2][0:3]; always_ff @(posedge clk) begin if (we && i < 3) m[i][k][j] <= d; q <= i < 3 ? m[i][k][j] : 4'hf; row <= m[2][k]; end endmodule
