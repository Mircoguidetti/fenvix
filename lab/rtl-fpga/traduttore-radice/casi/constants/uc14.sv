module uc14(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
genvar i; generate for (i = 3'd0; i < 3'd7 + 3'd1; i = i + 1) begin : g always @(posedge clk) q[i] <= d[i]; end endgenerate
endmodule
