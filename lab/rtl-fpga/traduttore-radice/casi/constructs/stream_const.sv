module stream_const(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam [11:0] K = {<<{8'h1d}}; always @(posedge clk) q <= K ^ d;
endmodule

