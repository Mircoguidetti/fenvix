module assert_else(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) begin assert (d != 8'hff) else q[0] <= 1; q <= d; end
endmodule

