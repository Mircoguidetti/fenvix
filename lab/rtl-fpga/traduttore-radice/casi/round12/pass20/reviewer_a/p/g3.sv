
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [3:0] y; and g[3:0] (y, a[3:0], b[3:0], c); assign o = y; assign e = a[3:0] & b[3:0] & {4{c}};
endmodule
