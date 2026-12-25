module d5(input clk, input [2:0] a, b, c, input [11:0] d, input we, output logic [11:0] q, output logic [23:0] r, output logic [3:0][2:0] pp, output logic [1:0][3:0][2:0] y3);
 logic [11:0] m [0:3][7:0]; logic [1:0][3:0][2:0] pk [2][-1:1]; always_ff @(posedge clk) begin if (we) m[a[1:0]][b][c[1:0]*3 +: 3] <= d[2:0]; pk[a[0]][int'(b[1:0])-1][c[0]][b[1:0]] <= d[5:3]; end
 always_comb begin q=m[c[1:0]][a]; r=pk[1][0]; pp=pk[0][-1][1]; y3='1; y3[a[0]][b[1:0]][c[1:0]] = d[7]; end endmodule
