module named_block_var(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) begin : blk reg [7:0] t; t = d + a; q <= t; end
endmodule

