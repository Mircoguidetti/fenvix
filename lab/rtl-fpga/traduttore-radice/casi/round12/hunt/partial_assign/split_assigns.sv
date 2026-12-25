module split_assigns(input clk, input [7:0] a, output [15:0] y, output logic [15:0] z);
  assign y[3:0] = a[7:4]; assign y[15:12] = y[3:0] + 4'd1; assign y[11:4] = {y[15:12], y[3:0]};
  always_comb z[7:0] = z[15:8] ^ a; assign z[15:8] = a + 8'd3;
endmodule
