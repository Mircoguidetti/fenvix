module real_rtoi_realtime(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function automatic integer f(input real x); f = $rtoi(x); endfunction always @(posedge clk) q <= f(2.7) + d;
endmodule

