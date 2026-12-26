module st2(input clk, input [15:0] a, output logic [15:0] y, output [15:0] e);
assign y = {<<3{a[8:0]}}; assign e = {a[2:0],a[5:3],a[8:6]} << 7;
endmodule
