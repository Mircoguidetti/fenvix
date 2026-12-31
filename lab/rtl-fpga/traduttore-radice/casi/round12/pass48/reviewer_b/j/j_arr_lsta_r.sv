module m(input clk, input [2:0] a, input [3:0] d, output logic [3:0] q); logic xx [2]; assign xx[0] = 1'b1, xx[1] = 1'b0; wire x = xx[0] | xx[1];
 always @(x or a[0]) q <= q + 4'd1;
endmodule
module t(input clk, input [2:0] a, input [3:0] d, output [3:0] q);  m u(.clk, .a, .d, .q); endmodule
