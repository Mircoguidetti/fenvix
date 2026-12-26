
module t_vb3(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0][3:0] v; assign o = v[j]; always_ff @(posedge clk) v[i+1][j[1:0] +: 2] <= d[1:0]; endmodule
