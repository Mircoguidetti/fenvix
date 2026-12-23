module cond_assign_ops(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [15:0] t; always @(posedge clk) begin t = q; t <<= i; t |= d; t %= 13'd4099; q <= t; end
endmodule

