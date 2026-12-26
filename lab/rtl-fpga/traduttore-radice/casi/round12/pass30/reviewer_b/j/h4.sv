// t - clk=2
module t(input clk, input [31:0] ad, output hit); assign hit = ad+32'd4==32'h40010000; endmodule
