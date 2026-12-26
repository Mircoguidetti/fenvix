`define BODY logic [7:0] v [3]; assign v = '{a, b, s}; assign o = v.sum(); wire [7:0] z = a + b + s; assign e = z;
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
