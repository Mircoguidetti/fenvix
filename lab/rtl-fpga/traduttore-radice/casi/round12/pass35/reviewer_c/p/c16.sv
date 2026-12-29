module t(input clk, input [3:0] a, output logic [3:0] y); logic s; wire g; assign g = s ? ~clk : clk; always @(posedge clk) if (a == 3) s <= ~s; always @(posedge g) y <= y + 1; endmodule
