module t_x6(input clk, input [2:0] s, input [7:0] a, output logic y, z); assign y = (a === 8'hx5); assign z = (a !== 8'bz); endmodule //SIM a=5;a=0;a=0x15 -> y,z
