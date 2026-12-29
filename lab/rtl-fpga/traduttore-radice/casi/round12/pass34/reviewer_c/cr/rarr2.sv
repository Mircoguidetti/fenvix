module t(input clk, input [6:0] d, output [6:0] q);
real v [0:1]; initial begin v[0] = 1.5; v[1] = 2; end assign q = d + 7'(int'(v[0]));
endmodule
