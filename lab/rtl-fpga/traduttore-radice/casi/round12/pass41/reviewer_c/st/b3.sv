module b3(input clk, input [3:0][2:0] p, input [3:0] v, input [3:0][7:0] d, output logic [7:0] y); logic [7:0] m [8][4];
for (genvar k = 0; k < 4; k++) always_ff @(posedge clk) if (v[k]) m[(p[k] + 3) & 7][k] <= d[k]; assign y = m[p[0]][p[1][1:0]]; endmodule
