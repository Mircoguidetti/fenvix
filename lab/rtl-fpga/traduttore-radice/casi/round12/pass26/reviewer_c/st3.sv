module st3(input clk, input [15:0] a, output logic [15:0] y, output [15:0] e);
assign y = {<<16387{a[8:0]}}; assign e = {a[8:0], 7'b0};
endmodule
