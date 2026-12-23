module stream_param_width(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [23:0] x, y; stream_param_width_c #(12) u(clk, d, x[11:0]); stream_param_width_c #(8) v(clk, e, y[7:0]); assign x[23:12] = 0, y[23:8] = 0; always @(posedge clk) q <= x ^ y;
endmodule
module stream_param_width_c #(parameter W = 8)(input clk, input [7:0] d, output reg [W-1:0] x); always @(posedge clk) x <= {<<{d}}; endmodule
