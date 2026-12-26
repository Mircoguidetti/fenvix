
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
let mx(x, y) = x > y ? x : y; assign o = mx(s, q); assign e = s > q ? s : q;
endmodule
