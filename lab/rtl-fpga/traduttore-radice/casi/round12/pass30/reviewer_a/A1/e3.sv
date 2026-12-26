module e3(input clk, input rev, input [4:0] b, output reg [7:0] y);
  function [4:0] f(input en, input [4:0] b); integer i;
    if (!en) f = b; else for (i = 0; i < 5; i = i + 1) f[i] = b[4-i];
  endfunction
  always @(posedge clk) y <= f(rev, b) + 8'd1;
endmodule
