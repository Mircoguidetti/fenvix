package x_tdparam_p; typedef logic signed [7:0] s8; typedef logic signed [15:0] s16; endpackage
module x_tdparam import x_tdparam_p::*; (input clk, input [7:0] d, input [15:0] g, output reg [15:0] q, output reg [7:0] p);
  s16 acc; s8 w; assign w = d;
  function automatic s8 sat(input s16 v); sat = v[15:8] > v[7:0] ? 8'sd127 : v[7:0]; endfunction
  always @(posedge clk) begin acc <= acc + w * w; q <= acc >>> 2; p <= sat(g); end
endmodule
