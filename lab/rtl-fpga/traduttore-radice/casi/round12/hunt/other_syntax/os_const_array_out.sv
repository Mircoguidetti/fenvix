module os_const_array_out(input clk, input [7:0] a, output logic [7:0] y); localparam logic [7:0] K [0:4] = '{1, 2, 3, 4, 5}; assign y = K[a[2:0]]; endmodule
