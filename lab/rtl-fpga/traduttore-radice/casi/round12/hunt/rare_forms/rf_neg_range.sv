module rf_neg_range(input clk, input [7:0] a, input signed [2:0] i, output logic [4:-3] q, output logic [3:0] r, output logic z);
  logic [-1:-8] n; assign q = a; assign n = a; assign r = {q[4], q[-3], n[-1], n[-8]}; assign z = i >= -3 ? q[i] : 1'b0;
endmodule
