module t(input clk, input [7:0] a, output wire y);
 wire x; xor (x, a[0], a[1], a[2]); not n1(y, x);
endmodule
