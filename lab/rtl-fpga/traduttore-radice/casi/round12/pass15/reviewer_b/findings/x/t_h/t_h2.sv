module t_h2(input clk, input [3:0] a, output logic y, z); assign y = a === 4'b1zz0; assign z = a !== 4'bzzz1; endmodule //SIM a=8;a=1;a=2 -> y,z
