module r2(input clk, input rst, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [2][3][4];
 always_ff @(posedge clk) if (rst) m[1][2] <= '{default:8'h5}; else begin if (w[1]) m[1] <= m[0]; m[w[0]][a % 3][a] <= d; q <= m[1][2][a]; q2 <= m[1][a%3][w]; if (d[7:4] == 3) m[0][1] <= '{d, 8'd2, q, 8'd4}; end
endmodule
