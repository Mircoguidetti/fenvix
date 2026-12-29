module t(input clk, input [15:0] a, input [3:0] i, n, output y, output reg [15:0] w);
  wire [16:1] v = a;
  assign y = v[(i + n) >> 1];
  always @(posedge clk) begin w <= 0; w[(i + n) >> 1] <= 1; end
endmodule
