module a6(input clk, input [3:0][1:0] p, input [3:0] v, input [3:0][7:0] d, output logic [3:0][3:0][7:0] g);
for (genvar k = 0; k < 4; k++) always_ff @(posedge clk) if (v[k]) g[(p[k] + 1) % 4][k] <= d[k]; endmodule
