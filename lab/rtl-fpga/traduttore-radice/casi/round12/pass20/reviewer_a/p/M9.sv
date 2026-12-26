`define BODY logic [15:0] y; assign y = 8'({<<{a}}); assign o = y; assign e = {a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7]};
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
