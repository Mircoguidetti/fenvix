module t2(input clk, input vld, input [7:0] a, output logic [7:0] y);
  always_ff @(posedge clk iff (vld && a inside {[8'd3:8'd90]})) y <= a;
endmodule
