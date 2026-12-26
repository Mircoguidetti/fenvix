module t_sumidx(input clk, input [7:0] a, output logic o); logic [3:0] f [2]; assign f[0] = a[3:0]; assign f[1] = a[7:4]; wire [31:0] k = {a, a, a, a}; assign o = k[f.sum()]; endmodule
