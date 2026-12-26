module g4(input clk, input [36:0] b, input [11:0] c, output reg [39:0] y, output reg [15:0] z);
  function automatic [36:0] f(input [36:0] b); /* verilator no_inline_task */
    for (int i = 0; i < 37; i = i + 1) f[i] = b[36-i];
  endfunction
  function [11:0] g(input [11:0] b); /* verilator no_inline_task */ begin
    g[11:6] = b[5:0]; g[5:0] = b[11:6]; end
  endfunction
  always @(posedge clk) begin y <= {3'd0, f(b)}; z <= {4'd0, g(c)}; end
endmodule
