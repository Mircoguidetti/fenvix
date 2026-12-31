module m(input clk, input [2:0] a, input [3:0] d, output logic [3:0] q, input x); 
 always @(x or a[0]) q <= 4'd5;
endmodule
module t(input clk, input [2:0] a, input [3:0] d, output [3:0] q); wire o = 1'b1; m u(.clk, .a, .d, .q, .x(o)); endmodule
