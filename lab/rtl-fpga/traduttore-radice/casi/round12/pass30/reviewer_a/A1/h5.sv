module h5(input clk, input [11:0] b, output reg [15:0] y);
  function [11:0] f(input en, input [11:0] b); begin
    if (!en) f = b; else begin f[11:6] = b[5:0]; f[5:0] = b[11:6]; end end
  endfunction
  reg [3:0] c = 0;
  always @(posedge clk) begin c <= c + 1; y <= {4'd0, f(!c[3], b)}; end
endmodule
