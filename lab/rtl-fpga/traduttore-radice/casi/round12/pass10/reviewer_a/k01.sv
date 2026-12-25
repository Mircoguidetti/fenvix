// two instances of a clocked child with a division, parameters, functions with constant arguments: is there a NOTE too many?
module kc #(parameter N = 3)(input clk, input [15:0] a, output reg [15:0] q); 
  function [15:0] dv(input [15:0] x, input [15:0] y);
    dv = x / y;
  endfunction
  integer i;
  always @(posedge clk) begin
    q <= dv(a, N) + 1;
    for (i = 1; i < 3; i = i + 1)
      q[i] <= a / i;
  end
endmodule
module k01(input clk, input [15:0] a, output [15:0] q, r, s, output reg [15:0] w);
  kc #(4) u(clk, a, q); kc #(1) v(clk, a, r);
  wire [15:0] four = 4;
  assign s = a / four;
  always @(posedge clk)
    w <= a / (a - a + 8);
endmodule
