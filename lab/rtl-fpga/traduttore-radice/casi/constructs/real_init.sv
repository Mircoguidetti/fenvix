module real_init(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] w = 6.5; always @(posedge clk) begin w <= w + 1; q <= w + d; end
endmodule

