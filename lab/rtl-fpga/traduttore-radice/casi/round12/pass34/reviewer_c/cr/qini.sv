module t(input clk, input [6:0] d, output [6:0] q);
int z[$]; initial z.push_back(3); assign q = d;
endmodule
