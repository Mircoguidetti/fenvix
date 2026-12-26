module e1(input clk, input rev, input [36:0] b, output reg [39:0] y);
  function [36:0] f(input en, input [36:0] b); integer i;
    if (!en) f = b; else for (i = 0; i < 37; i = i + 1) f[i] = b[36-i];
  endfunction
  always @(posedge clk) y <= f(rev, b) + 40'd1;
endmodule
