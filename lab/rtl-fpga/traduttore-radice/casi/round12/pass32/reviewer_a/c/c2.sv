// c2 an element, pin constant
module s(output [7:0] q); assign q = 8'd5; endmodule
module t(input clk, output [7:0] y, output reg [7:0] r); logic [7:0] m [0:1] = '{8'd1, 8'd2}; s u(m[0]); initial r = m[0]; always @(posedge clk) r <= r + 1; assign y = m[1]; endmodule
