module dv(input signed [31:0] a, b, output signed [31:0] q); assign q = a / b; endmodule
module rd(input [79:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module t_or2(input clk, input [1:0] p, q, r, input s, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[({p, 3'b0} | {3'b0, q}) | 5'(r)] <= d; assign o = m[q]; endmodule
