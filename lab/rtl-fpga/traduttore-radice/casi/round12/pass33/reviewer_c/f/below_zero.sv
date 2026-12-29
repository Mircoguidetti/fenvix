module t(input clk, input [15:0] a, input [3:0] i, n, output y, output reg [15:0] w);
  wire [7:-8] v = a;               // fixed point: 8 bits before the point, 8 after
  assign y = v[(i + n) >> 1];      // the index has 4 bits: 9 + 9 is 2, and 2 >> 1 is 1
  always @(posedge clk) begin w <= 0; w[(i + n) >> 1] <= 1; end
endmodule
