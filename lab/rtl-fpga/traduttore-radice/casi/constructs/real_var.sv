module real_var(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  real x; always @(posedge clk) begin x = d * 0.5; q <= x; end
endmodule

