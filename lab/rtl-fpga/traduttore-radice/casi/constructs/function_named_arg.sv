module function_named_arg(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function automatic [7:0] f(input [7:0] x, input signed [7:0] y); return x - (y >>> 1); endfunction always @(posedge clk) q <= f(.y(d), .x(c));
endmodule

