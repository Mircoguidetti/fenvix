
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic co; logic [7:0] y; assign {co, y} = a - b; assign o = {co, y}; assign e = {a < b, 8'(a - b)};
endmodule
