module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); logic e; task tk; y = {4{e}}; e = d[0]; endtask always_comb tk; assign z = 0; endmodule
