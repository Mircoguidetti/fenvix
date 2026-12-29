module t(input clk, output logic [3:0] y, z); logic [3:0] w; always @* w = 4'd6; assign y = w; always_ff @(posedge clk) z <= w; endmodule
