module t(input clk, input a, output logic q); logic d; assign #1 d = a; always @(posedge clk) q <= #1 d; endmodule
