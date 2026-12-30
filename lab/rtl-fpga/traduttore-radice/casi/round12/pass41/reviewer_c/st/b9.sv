module b9(input clk, input [3:0] a, output logic [3:0] y); wire [3:0] c; assign c[0] = a[0]; assign c[3:1] = c[2:0] & a[3:1]; assign y = c; endmodule
