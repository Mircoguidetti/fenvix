module rf_strength(input clk, input a, b, output q); wire w; assign (weak0, weak1) w = a; assign (strong0, strong1) w = b; assign q = w; endmodule
