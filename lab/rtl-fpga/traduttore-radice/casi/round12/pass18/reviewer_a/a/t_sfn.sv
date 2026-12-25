module t_sfn(input clk, input [7:0] a, b, output reg [7:0] y, z);
  function [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[0]) t = x; f = t; end endfunction
  always @(posedge clk) begin y <= f(a); z <= f(b); end
endmodule
