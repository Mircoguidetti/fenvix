//C clk=2
module maskcmp(input clk, input [2:0] op, input [31:0] d, output logic y, z); assign y = d < {32{op == 3'd1}}; assign z = {32{op == 3'd1}} < {32{op[0]==d[0]}}; endmodule
