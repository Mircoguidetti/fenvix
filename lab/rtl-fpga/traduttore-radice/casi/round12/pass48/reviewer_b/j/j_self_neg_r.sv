module m(input clk, input [2:0] a, input [3:0] d, output logic [3:0] q); wire x = a[0] & !a[0];
 always @(negedge x) q <= q + 4'd1;
endmodule
module t(input clk, input [2:0] a, input [3:0] d, output [3:0] q);  m u(.clk, .a, .d, .q); endmodule
