module os_array_param_2d(input clk, input [7:0] a, output logic signed [31:0] y); localparam logic signed [7:0] K [2][3] = '{'{1, -2, 3}, '{-4, 5, -6}}; assign y = K[a[0]][a[2:1] % 3]; endmodule
