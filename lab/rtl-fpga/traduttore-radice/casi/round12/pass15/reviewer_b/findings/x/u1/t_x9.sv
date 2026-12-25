module t_x9(input clk, input [7:0] a, output logic y, z, w); assign y = a > -1; assign z = $signed(a) > -1; assign w = a - 1 < 0; endmodule //SIM a=0;a=255 -> y,z,w
