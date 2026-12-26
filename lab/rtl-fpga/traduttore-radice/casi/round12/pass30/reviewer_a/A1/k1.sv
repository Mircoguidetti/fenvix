module k1(input clk, input [2:0] n, input [11:0] b, output reg [15:0] y);
  function [11:0] f(input en, input [11:0] b, input [3:0] n); integer i; begin
    if (!en) f = 12'd0; else for (i = 0; i < 12; i = i + 1) f[i ^ n] = b[i]; end
  endfunction
  reg [3:0] c = 0;
  always @(posedge clk) begin c <= c + 1; y <= {4'd0, f(!c[3], b, 4'(n[1:0]))}; end
endmodule
