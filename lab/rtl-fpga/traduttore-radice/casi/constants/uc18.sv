module uc18(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
generate if (-1 < 1'b1) always @(posedge clk) q <= d; else always @(posedge clk) q <= ~d; endgenerate
endmodule
