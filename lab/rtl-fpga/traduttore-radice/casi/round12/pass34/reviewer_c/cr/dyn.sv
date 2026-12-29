module t(input clk, input [6:0] d, output [6:0] q);
int z[]; initial begin z = new[3]; z[0] = 3; end assign q = d;
endmodule
