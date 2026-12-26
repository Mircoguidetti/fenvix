module g1(input clk, input [36:0] b, input [4:0] c, output reg [39:0] y, output reg [7:0] z);
  function [36:0] f(input [36:0] b); /* verilator no_inline_task */ integer i;
    for (i = 0; i < 37; i = i + 1) f[i] = b[36-i];
  endfunction
  function [4:0] g(input [4:0] b); /* verilator no_inline_task */ integer i;
    for (i = 0; i < 5; i = i + 1) g[i] = b[4-i];
  endfunction
  always @(posedge clk) begin y <= {3'd0, f(b)}; z <= {3'd0, g(c)}; end
endmodule
