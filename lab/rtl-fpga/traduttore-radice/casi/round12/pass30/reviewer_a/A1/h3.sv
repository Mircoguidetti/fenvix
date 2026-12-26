module h3(input clk, input [99:0] b, output reg [103:0] y);
  function [99:0] f(input en, input [99:0] b); integer i;
    if (!en) f = b; else for (i = 0; i < 100; i = i + 1) f[i] = b[99-i];
  endfunction
  reg [3:0] c = 0;
  always @(posedge clk) begin c <= c + 1; y <= {4'd0, f(!c[3], b)}; end
endmodule
