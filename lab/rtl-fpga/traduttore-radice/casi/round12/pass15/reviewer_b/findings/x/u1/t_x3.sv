module t_x3(input clk, input [2:0] s, output logic y, z, w); assign y = s == 3'b1x0; assign z = s != 3'b1x0; assign w = s ==? 3'b1x0; endmodule //SIM s=4;s=6;s=1 -> y,z,w
