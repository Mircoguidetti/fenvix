module t(input clk, input [7:0] d, output logic [7:0] q, output wire [3:0] z); wire [7:0] w; assign w[3:0] = d[3:0]; always_ff @(posedge clk) q <= w; endmodule
