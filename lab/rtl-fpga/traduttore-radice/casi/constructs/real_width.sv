module real_width(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam real R = 2.6; reg [7:0] t [0:3]; localparam W = int'(R); wire [W-1:0] x = d; always @(posedge clk) q <= x;
endmodule

