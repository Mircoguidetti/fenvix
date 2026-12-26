module t(input clk, input signed [3:0] i, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [-8:7]; always_ff @(posedge clk) m[i] <= d; assign q = m[i];
endmodule
