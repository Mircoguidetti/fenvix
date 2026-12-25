module t_g2(input clk, input a, e, output y, z); wire p; assign p = e ? a : 1'bz; assign y = (p === 1'bz); assign z = (p === 1'bz) ? 1'b1 : p; endmodule //SIM a=0,e=0;a=0,e=1;a=1,e=1 -> y,z
