module bit_two_state(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  bit [3:0] w; int k; always @(posedge clk) begin w <= c; k <= e; q <= w + k; end
endmodule

