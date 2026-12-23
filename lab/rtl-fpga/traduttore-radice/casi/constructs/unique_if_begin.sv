module unique_if_begin(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) unique if (a) begin : x q <= d; end : x else begin if (b) q <= c; end
endmodule
