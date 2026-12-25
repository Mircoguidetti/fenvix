module t(input clk, input [7:0] d, output logic [7:0] q); wire [7:0] w; assign w[3:0]=4'h3; assign w[7:4]=d[3:0]; always_ff @(posedge clk) q <= w; endmodule
