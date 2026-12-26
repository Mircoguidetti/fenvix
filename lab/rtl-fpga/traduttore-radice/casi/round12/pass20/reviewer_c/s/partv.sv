module t_partv(input clk, input [3:0] d, output logic [3:0] o); logic [4:0] v; assign v[0] = d[0]; always_ff @(posedge clk) v[4:1] <= v[3:0]; assign o = v[4:1]; endmodule
