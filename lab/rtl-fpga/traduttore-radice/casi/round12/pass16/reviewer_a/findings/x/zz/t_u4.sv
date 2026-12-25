module t_u4(input clk, input a, b, output logic o); logic t; assign #2 t = a; always_ff @(posedge clk) o <= t; endmodule
