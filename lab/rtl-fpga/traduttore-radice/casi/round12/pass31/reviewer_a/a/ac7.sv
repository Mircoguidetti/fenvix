module t(input clk, input [2:0] i, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [8:1]; always_ff @(posedge clk) m[i + 1] <= d; assign q = m[i + 1];
endmodule
