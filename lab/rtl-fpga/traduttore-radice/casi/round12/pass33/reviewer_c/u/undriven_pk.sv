package p; logic [3:0] v; endpackage
module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); assign y = p::v; assign z = 0; endmodule
