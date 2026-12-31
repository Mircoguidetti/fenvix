module m(input clk, input [2:0] a, input [3:0] d, output logic [3:0] q, input x); 
 wire z = clk & x; always @(posedge z) q <= q + 4'd1;
endmodule
module t(input clk, input [2:0] a, input [3:0] d, output [3:0] q);  m u(.clk, .a, .d, .q, .x(1'b1)); endmodule
