module uc15(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
generate if (4'd15 + 4'd1) always @(posedge clk) q <= d; else always @(posedge clk) q <= ~d; endgenerate
endmodule
