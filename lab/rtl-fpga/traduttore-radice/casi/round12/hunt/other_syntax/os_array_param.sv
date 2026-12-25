module os_array_param(input clk, input [7:0] a, output logic [31:0] y); localparam int K [4] = '{1, -2, 3, -4}; assign y = K[a[1:0]] >>> 1; endmodule
