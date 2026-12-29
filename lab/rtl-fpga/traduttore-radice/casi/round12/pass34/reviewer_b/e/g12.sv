module t(input logic clk, input logic [7:0] a, output logic [31:0] y); enum logic signed [2:0] {A=-1, B=2} e; assign e = a[0] ? A : B; assign y = e; endmodule
