//C clk=2
module q1(input clk, input [7:0] a, b, output logic [39:0] y0, y1, y2); logic [7:0] m [4]; always_ff @(posedge clk) m[a[1:0]] <= b; assign y0 = {a[7:0], 32'(-m[b[1:0]])}; assign y1 = {a[7:0], 32'(~m[b[1:0]])}; assign y2 = {a[7:0], 32'(m[0] - m[b[1:0]])}; endmodule
