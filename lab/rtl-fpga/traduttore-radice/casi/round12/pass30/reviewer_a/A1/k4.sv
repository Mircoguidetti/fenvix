module k4(input clk, input [1:0] n, input [9:0] b, output reg [15:0] y);
  function [9:0] f(input en, input [9:0] b, input [1:0] n); integer i; begin
    if (!en) f = 10'd0; else begin f[9:4] = b[5:0]; for (i = 0; i < 4; i = i + 1) f[2'(i) + n] = b[i + 6]; end end
  endfunction
  reg [3:0] c = 0;
  always @(posedge clk) begin c <= c + 1; y <= {6'd0, f(!c[3], b, n)}; end
endmodule
