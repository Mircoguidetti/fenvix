module t10(input clk, rst, en, input [7:0] thr, output logic pwm, output logic [7:0] c); // pwm, clock enable, compare
 always_ff @(posedge clk) if (rst) c <= '0; else if (en) c <= c + 8'd1; assign pwm = c < thr; endmodule
