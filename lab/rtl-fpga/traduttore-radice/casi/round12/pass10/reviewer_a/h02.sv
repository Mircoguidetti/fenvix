module h02(input clk, input signed [3:0] a, output reg [63:0] t, output reg signed [63:0] u, output reg [7:0] w);
  always @(posedge clk) begin t <= 64'd1 << (a * 9); u <= 64'sh8000000000000000 / (a[0] ? -64'sd1 : 64'sd2); w <= 8'sh80 / (a[0] ? -8'sd1 : 8'sd2); if (a[1]) w <= 8'd200 >> a; if (a[2]) u <= -64'sd7 >>> a; if (a == 3) t <= ~64'(a < 1) >> 3; end
endmodule
