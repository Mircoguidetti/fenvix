module t(input clk, input a,b, output reg y,z); always @(posedge clk) fork y<=a; z<=y; join_none endmodule
