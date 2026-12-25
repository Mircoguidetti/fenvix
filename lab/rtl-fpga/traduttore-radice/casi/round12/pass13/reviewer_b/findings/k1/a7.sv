module a7(input clk, input [3:0] a, output [3:0] y); supply0 gnd; supply1 vdd; wire [3:0] m; assign m = {vdd, a[2:0]}; assign y = m | {4{gnd}}; endmodule
