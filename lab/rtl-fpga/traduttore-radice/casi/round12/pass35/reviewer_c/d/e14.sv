module t(input clk, input [2:0] d, input e, output logic [3:0] q); logic [3:0] g[2]; always_ff @(posedge clk) for (int i=0;i<2;i++) if (e ^ i[0]) g[i] <= g[1-i] + d; assign q = g[0] ^ g[1]; endmodule
