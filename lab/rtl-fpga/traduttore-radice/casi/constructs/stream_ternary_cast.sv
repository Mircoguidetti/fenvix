module stream_ternary_cast(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [7:0] r = {<<{d}}; always @(posedge clk) q <= a ? r : {8'd0, d};
endmodule

