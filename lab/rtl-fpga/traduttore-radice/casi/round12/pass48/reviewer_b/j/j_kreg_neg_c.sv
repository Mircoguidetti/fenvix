module m(input clk, input [2:0] a, input [3:0] d, output logic [3:0] q); logic x = 1'b1; always @(posedge clk) x <= x | 1'b1;
 always @(negedge x) q <= 4'd5;
endmodule
module t(input clk, input [2:0] a, input [3:0] d, output [3:0] q);  m u(.clk, .a, .d, .q); endmodule
