module n04(input clk, input [15:0] v, output reg [15:0] q);
  function [15:0] dv(input [15:0] x, input [15:0] y);
    dv = x / y;
  endfunction
  always @(posedge clk)
    q <= dv(v, 16'd8);
endmodule
