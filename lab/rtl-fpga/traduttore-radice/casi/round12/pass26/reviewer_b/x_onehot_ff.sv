//C clk=2 rst_n
module onehot_ff(input clk, rst_n, input [2:0][1:0] i, input [2:0] e, output logic [2:0][2:0] g); for (genvar j = 0; j < 3; j++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) g[j] <= '0; else if (e[j] && i[j] < 3) g[j][i[j]] <= ~g[j][i[j]]; endmodule
