module stream_member(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  struct packed {logic [10:0] x; logic [4:0] y;} s; always @(posedge clk) begin s.x = {<<{d}}; s.y = 5'd3; q <= s; end
endmodule

