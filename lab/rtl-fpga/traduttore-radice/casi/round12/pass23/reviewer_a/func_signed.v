module t(input clk, input signed [15:0] a, input [15:0] acc, output reg [15:0] o);
  function [15:0] step(input signed [15:0] v, input [15:0] b); step = b + $signed(v >>> 4); endfunction
  localparam [15:0] INIT = step(16'sd160, 16'd5);
  initial o = INIT;
  always @(posedge clk) o <= step(a, acc);
endmodule
