// the usual table of a seven segment display, filled by an `initial`
module div_crash5(input clk, input [6:0] n, output reg [6:0] tens);
  reg [6:0] seg [0:9]; initial begin seg[0] = 7'h3f; seg[1] = 7'h06; seg[2] = 7'h5b; seg[3] = 7'h4f; seg[4] = 7'h66; seg[5] = 7'h6d; seg[6] = 7'h7d; seg[7] = 7'h07; seg[8] = 7'h7f; seg[9] = 7'h6f; end
  always @(posedge clk) tens <= seg[n / 10];
endmodule
