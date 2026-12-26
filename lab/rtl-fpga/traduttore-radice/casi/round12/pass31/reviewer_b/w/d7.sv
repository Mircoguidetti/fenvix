module d7(input clk, input [3:0] a, output logic [7:0] y); logic [7:0] r = 8'hA5; assign r[3:0] = a; initial y = 1; always @(posedge clk) if (r[7]) y <= y + 1; endmodule
