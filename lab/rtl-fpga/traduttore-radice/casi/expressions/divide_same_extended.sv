module divide_same_extended(input clk, input signed [5:0] i6s, input signed [32:0] i33s, output reg [32:0] q, output reg [32:0] r, output reg [32:0] t, output reg [32:0] u);
  always @(posedge clk) begin q <= (i6s / i6s) << 3; r <= i6s / i6s; t <= ((i6s / i6s) << 3) - i33s; u <= ((i6s / i6s) << 3) + 33'divide_same_extended; end
endmodule
