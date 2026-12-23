module real_part_select(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam real R = 3.5; always @(posedge clk) q <= d[int'(R) -: 2];
endmodule

