module unique_if_function(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function automatic [7:0] f(input x, y, input [7:0] v); f = 1; unique if (x) f = v; else if (y) f = v + 1; endfunction always @(posedge clk) q <= f(a, b, d);
endmodule
