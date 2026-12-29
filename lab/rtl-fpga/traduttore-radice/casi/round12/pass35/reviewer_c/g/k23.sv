module t(input clk, input [3:0] a, output logic [3:0] y); real r[2]; assign r[0] = a; assign r[1] = r[0]*2.0; always_ff @(posedge clk) y <= a; endmodule
