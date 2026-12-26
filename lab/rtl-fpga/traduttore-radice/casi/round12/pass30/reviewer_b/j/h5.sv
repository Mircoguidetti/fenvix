// t - clk=2
module t(input clk, input [31:0] ad, output hit); assign hit = (ad^32'h40010000)==0; endmodule
