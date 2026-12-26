module e2(input clk, input rev, input [2:0] n, input [4:0] b, output reg [7:0] y);
  function [4:0] f(input en, input [4:0] b, input [2:0] n); integer i;
    if (!en) f = b; else for (i = 0; i <= n; i = i + 1) f[i] = b[4-i];
  endfunction
  always @(posedge clk) y <= f(rev, b, n) + 8'd1;
endmodule
