
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x, y; assign {x, y} = a * b; assign o = {x, y}; assign e = a * b;
endmodule
