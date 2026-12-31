module m(input clk, input [2:0] a, input [3:0] d, output logic [3:0] q, input x); 
 wire z = ~x | a[2]; always @(posedge z) q <= d;
endmodule
module t(input clk, input [2:0] a, input [3:0] d, output [3:0] q);  m u(.clk, .a, .d, .q, .x(1'b1)); endmodule
