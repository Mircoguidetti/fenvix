module t_g1(input clk, input a, output y, z); assign y = (a === 1'bz) ? 1'b1 : a; assign z = a !== 1'bz; endmodule //SIM a=0;a=1 -> y,z
