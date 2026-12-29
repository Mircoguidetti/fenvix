module t(input clk, input a, output logic [3:0] y, z); logic [3:0] w = 4'd2; always @(a) w = 4'd6; assign y = w; always_ff @(posedge clk) z <= w; endmodule
