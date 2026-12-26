
module t_lat(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] v; assign o = v; always_latch if (d[7]) v[i+1] = d[0]; endmodule
