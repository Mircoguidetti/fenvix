// 128 channels: numerator and denominator go through 32 registers each, then they are divided
module dv(input clk, rst, input [15:0] x, y, input [6:0] sel, output reg [15:0] q);
  reg [15:0] n [0:127][0:31], d [0:127][0:31]; reg [15:0] r [0:127];
  genvar i; integer k;
  generate for (i = 0; i < 128; i = i + 1) begin : ch
    integer j;
    always @(posedge clk) begin
      n[i][0] <= (i == 0) ? x : n[(i+128-1)%128][31] + x; d[i][0] <= (i == 0) ? y : d[(i+128-1)%128][31] ^ y;
      for (j = 1; j < 32; j = j + 1) begin n[i][j] <= n[i][j-1]; d[i][j] <= d[i][j-1]; end
      r[i] <= n[i][31] / d[i][31];
    end
  end endgenerate
  always @(posedge clk) q <= r[sel];
endmodule
