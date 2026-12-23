module function_default_arg(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function automatic [7:0] f(input [7:0] x, input [7:0] y = 8'd7); return x + y; endfunction always @(posedge clk) q <= f(d) ^ f(c, d);
endmodule

