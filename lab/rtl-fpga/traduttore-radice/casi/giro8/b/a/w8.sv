module w8(input clk, input [7:0] d, input s, output reg [7:0] c, output reg [7:0] e);
  always @(posedge clk) begin : x reg [7:0] t; if (s) t = d; c <= t; end
  always @(posedge clk) begin : y static int k = 3; k = k + 1; e <= k; end
endmodule
