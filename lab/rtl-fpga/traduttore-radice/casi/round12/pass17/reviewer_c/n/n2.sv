module t(input clk, input go, output logic [3:0] y); logic [3:0] st = 4'd2; logic [3:0] nx = 4'd7; always @(posedge clk) if (go) st <= nx; always_comb nx = st + 1; assign y = nx; endmodule
