module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [1:0][1:0][1:0] c; assign c = a; assign y = {c[a[0]], c[1][a[1]], c[0][1:0]};
endmodule
