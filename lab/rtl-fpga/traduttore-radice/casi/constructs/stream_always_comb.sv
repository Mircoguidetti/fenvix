module stream_always_comb(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  logic [9:0] w; always_comb w = {<<{d}}; always @(posedge clk) q <= w;
endmodule

