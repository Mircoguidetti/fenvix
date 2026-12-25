module t_onlyclkinit(input clk, output logic [3:0] y); logic [3:0] c; initial begin c = 3; c = c + 2; end always_ff @(posedge clk) c <= c + 1; assign y = c; endmodule
