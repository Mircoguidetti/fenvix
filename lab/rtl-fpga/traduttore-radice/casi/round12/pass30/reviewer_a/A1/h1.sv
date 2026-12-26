module h1(input clk, input [36:0] b, output reg [39:0] y);
  function [36:0] f(input en, input [36:0] b); integer i;
    if (!en) f = b; else for (i = 0; i < 37; i = i + 1) f[i] = b[36-i];
  endfunction
  reg [3:0] c = 0;
  always @(posedge clk) begin c <= c + 1; y <= {3'd0, f(!c[3], b)}; end
endmodule
