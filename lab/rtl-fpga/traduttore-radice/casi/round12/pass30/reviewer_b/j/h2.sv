// t - clk=2
module t(input clk, input [31:0] ad, output hit); parameter BASE=32'h40010000, MASK=32'hfffff000; assign hit = (ad&MASK)==BASE; endmodule
