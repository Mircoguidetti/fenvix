module t_l3(input a, output [7:0] y, z); localparam L = "AB"; localparam K = 'h1_FFFF_FFFF >> 28; assign y = L >> 8; assign z = K; endmodule //S a=0 //O y,z //W 41 1f
