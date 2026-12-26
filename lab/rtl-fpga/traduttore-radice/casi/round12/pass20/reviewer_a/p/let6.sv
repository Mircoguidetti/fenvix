
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
let p(x) = ^x; assign o = p(a) + p(b); assign e = (^a) + (^b);
endmodule
