module t(input clk, input [6:0] d, output [6:0] q);
int z[$]; initial begin z = '{1,2}; z[0] = 3; end assign q = d;
endmodule
