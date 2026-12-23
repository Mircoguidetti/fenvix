module enum_int_base(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  enum {X, Y, Z} s; always @(posedge clk) begin s <= a ? Y : Z; q <= s + d; end
endmodule

