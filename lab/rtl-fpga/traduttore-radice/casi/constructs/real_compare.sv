module real_compare(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam real R = 2.0; always @(posedge clk) q <= (R > 1.5 ? d : c) + (R == 2 ? 1 : 0);
endmodule

