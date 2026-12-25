module t(input clk, input go, output logic [3:0] y); logic [3:0] st, nx; initial begin st = 2; nx = 7; end always @(posedge clk) if (go) st <= nx; always @* nx = st + 1; assign y = nx; endmodule
