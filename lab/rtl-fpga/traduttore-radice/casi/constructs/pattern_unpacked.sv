module pattern_unpacked(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  logic [3:0] w [0:3]; assign w = '{c, d[3:0], 4'd3, 4'd5}; always @(posedge clk) q <= w[i];
endmodule

