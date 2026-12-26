// t - clk=2
module t(input clk, input [31:0] ad, output hit); wire [31:0] o=ad-32'h40010000; assign hit = o<32'h1000; endmodule
