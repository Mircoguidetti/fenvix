module e5(input clk, input dir, input [36:0] b, output [36:0] z, output reg q);
  function [36:0] f(input en, input [36:0] b); integer i;
    if (!en) f = b; else for (i = 0; i < 37; i = i + 1) f[i] = b[36-i];
  endfunction
  assign z = f(dir, b);
  always @(posedge clk) q <= f(dir, b) == {b[3:0], b[36:4]};
endmodule
