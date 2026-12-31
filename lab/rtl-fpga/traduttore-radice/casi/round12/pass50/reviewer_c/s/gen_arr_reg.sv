
module gen_arr_reg (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [3:0][3:0] r; for (genvar i = 0; i < 4; i++) for (genvar j = 0; j < 4; j++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) r[i][j] <= 0; else if (v && a[1:0] == i) r[i][j] <= d[j]; assign y = r;
endmodule
