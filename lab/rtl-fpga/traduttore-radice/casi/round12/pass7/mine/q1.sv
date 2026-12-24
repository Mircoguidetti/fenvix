//C clk=2
module q1(input clk, input [1:0] a, input [1:0] b, input [1:0] o, output reg [1:0] t3);
  function [1:0] fn(input [1:0] p, input q); if (p[1]) fn = p + q; endfunction
  always @(posedge clk) begin  t3 = fn(b, a[0]); t3 = fn(o, a[1]); end
endmodule
