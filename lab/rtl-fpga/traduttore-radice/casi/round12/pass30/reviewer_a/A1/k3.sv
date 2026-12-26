module k3(input clk, input [2:0] n, input [11:0] b, output reg [15:0] y);
  function [11:0] f(input en, input [11:0] b); integer i; begin
    if (!en) f = 12'd0; else begin i = 0; while (i < 12) begin f[i] = b[11-i]; i = i + 1; end end end
  endfunction
  reg [3:0] c = 0;
  always @(posedge clk) begin c <= c + 1; y <= {4'd0, f(!c[3], b)}; end
endmodule
