module real_ternary_real(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam real R = 3.5; always @(posedge clk) q <= (R > 3 ? 4.5 : 1.5);
endmodule

