module disable_block(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [15:0] t; always @(posedge clk) begin : blk t = d; if (a) disable blk; t = t + 1; q <= t; end
endmodule

