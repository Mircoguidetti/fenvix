module t(input clk, input [7:0] a, output logic [7:0] y);
 localparam int unsigned P [3] = '{3{7}}; assign y = 8'(P[a[1:0]]);
endmodule
