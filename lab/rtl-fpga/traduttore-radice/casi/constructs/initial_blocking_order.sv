module initial_blocking_order(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] t = 5; initial t = t + 1; always @(posedge clk) begin t <= t + 1; q <= t; end
endmodule

