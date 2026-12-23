module q(input clk, input [3:0] d, output [3:0] o, output [3:0] o2);
  function [3:0] f(input [3:0] x); f = x*3; endfunction
  localparam [3:0] L = f(3);
  reg [3:0] a = f(5), b = L;
  always @(posedge clk) begin if (d[0]) a <= d; if (d[1]) b <= d; end
  assign o = a; assign o2 = b;
endmodule
