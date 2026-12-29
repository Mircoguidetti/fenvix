module t(input clk, input [7:0] d, output [7:0] q);
  reg [7:0] w; initial w[7:4] = 4'h5; assign w[3:0] = d[3:0]; always @(posedge clk) w[7:4] <= w[7:4] + 1; assign q = w;
endmodule
