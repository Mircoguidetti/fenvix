// t - clk=2
module t(input clk, input [31:0] ad, output hit); assign hit = ad inside {[32'h40010000:32'h40010fff]}; endmodule
