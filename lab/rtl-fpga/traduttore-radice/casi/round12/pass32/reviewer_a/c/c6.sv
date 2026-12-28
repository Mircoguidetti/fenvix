// c6 array, declaration that reads
module s(output [7:0] q); assign q = 8'd5; endmodule
module t(input clk, output [7:0] y, output [7:0] r); logic [7:0] m [0:1] = '{8'd1, 8'd2}; logic [7:0] k = m[0]; s u(m[0]); assign r = k; assign y = m[1]; always @(posedge clk) k <= k + m[0]; endmodule
