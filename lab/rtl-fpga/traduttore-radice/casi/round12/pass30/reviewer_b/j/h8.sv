// t - clk=2
module t(input clk, input [31:0] ad, output hit); assign hit = ad[31:12]==20'h40010; endmodule
