module b1(input clk, input [3:0][1:0] p, input [3:0] v, input [3:0][7:0] d, output logic [127:0] g);
for (genvar k = 0; k < 4; k++) always_ff @(posedge clk) if (v[k]) g[(4 * k + p[k]) * 8 +: 8] <= d[k]; endmodule
