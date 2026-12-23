module named_block_var_init(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) begin : blk automatic logic [7:0] t = d; t = t + a; q <= t; end
endmodule

