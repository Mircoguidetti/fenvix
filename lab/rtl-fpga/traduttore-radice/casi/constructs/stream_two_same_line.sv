module stream_two_same_line(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] t; reg [9:0] u; always @(posedge clk) begin t = {<<{c}}; u = {<<{c}}; q <= {t, u[7:0]}; end
endmodule

