//C clk=2
module maskshift(input clk, input [4:0] n, input [2:0] op, output logic [31:0] y, z); assign y = {32{op == 3'd1}} >> n; assign z = ~({32{op != 3'd4}} >> n); endmodule
