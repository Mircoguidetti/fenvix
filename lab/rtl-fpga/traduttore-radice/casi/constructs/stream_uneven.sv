module stream_uneven(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [6:0] t; always @(posedge clk) begin t = {<<3{d[6:0]}}; q <= t; end
endmodule

