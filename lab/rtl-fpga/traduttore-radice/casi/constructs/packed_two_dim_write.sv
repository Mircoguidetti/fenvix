module packed_two_dim_write(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [1:0][3:0] w; always @(posedge clk) begin w[a] <= c; q <= w; end
endmodule

