module t(input logic [31:0] a, output logic [7:0] y [4], output logic [31:0] z); assign {>>{y}} = a; assign z = {>>{y}}; endmodule
