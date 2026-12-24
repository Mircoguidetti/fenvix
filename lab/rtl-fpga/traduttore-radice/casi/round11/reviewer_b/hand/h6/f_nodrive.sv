//C clk=2
module f_nodrive(input clk, input [3:0] a, output [3:0] y, output reg [3:0] z, output [3:0] w); wire [3:0] n; assign y = a ^ n; reg [3:0] r; always @(posedge clk) z <= r | a; assign w[1:0] = a[1:0]; endmodule
