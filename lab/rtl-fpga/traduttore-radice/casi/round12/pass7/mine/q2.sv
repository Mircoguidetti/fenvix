module q2(input clk, input [1:0] b, input [1:0] p2, input [3:0] s, output [3:0] z);
  function [1:0] fn(input [1:0] p, input q); if (p[1]) fn = p + q; endfunction
  reg [1:0] m3 [0:1]; reg [1:0] o3;
  always @* begin m3[0] = p2; m3[1] = p2; m3[s[0]] = fn(2'd0, m3[s[2]][1]); o3 = m3[1] | b; end
  assign z = {o3, m3[0]};
endmodule
