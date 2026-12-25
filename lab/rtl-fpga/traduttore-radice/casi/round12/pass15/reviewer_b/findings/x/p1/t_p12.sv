module t_p12(input clk, input signed [7:0] a, output logic [15:0] x, y, z, w); assign x = a[7:0]; assign y = {a}; assign z = a * 2'd2; assign w = a >>> 1'b1; endmodule //SIM a=0x80 -> x,y,z,w
