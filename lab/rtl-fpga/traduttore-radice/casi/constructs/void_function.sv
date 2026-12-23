module void_function(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] t; function automatic void f(input [7:0] x, output [7:0] y); y = x + 1; endfunction always @(posedge clk) begin f(d, t); q <= t; end
endmodule

