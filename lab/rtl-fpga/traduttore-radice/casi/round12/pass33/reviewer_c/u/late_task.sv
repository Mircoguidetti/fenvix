module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); logic e; task tk; e <= d[0]; if (e) y <= d; else y <= 1; endtask always_comb tk; assign z = {4{e}}; endmodule
