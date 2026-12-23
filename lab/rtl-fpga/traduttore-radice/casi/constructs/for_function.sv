module for_function(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function automatic [3:0] f(input [7:0] x); integer k; begin f = 0; for (k = 0; k < 8; k = k + 1) f = f + x[k]; end endfunction always @(posedge clk) q <= f(d);
endmodule

