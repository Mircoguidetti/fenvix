module k2(input clk, input [2:0] n, input [11:0] b, output reg [15:0] y);
  function [11:0] f(input en, input [11:0] b, input [2:0] n); integer i, j; begin
    if (!en) f = 12'd0; else begin j = 0; for (i = 0; i < 12; i = i + 1) begin f[j] = b[i] ^ n[0]; j = j + 1; end end end
  endfunction
  reg [3:0] c = 0;
  always @(posedge clk) begin c <= c + 1; y <= {4'd0, f(!c[3], b, n)}; end
endmodule
