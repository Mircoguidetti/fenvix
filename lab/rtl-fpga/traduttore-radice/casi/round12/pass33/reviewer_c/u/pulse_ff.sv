module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); logic e; always @(posedge clk) begin e = 0; #0 e = d[0]; end always @(posedge e) z <= z + 1; assign y = 0; endmodule
