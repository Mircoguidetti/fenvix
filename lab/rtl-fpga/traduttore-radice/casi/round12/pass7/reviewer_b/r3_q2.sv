//C clk=2
module q2(input clk, input [7:0] a, b, output logic [39:0] y0, y1, y2); assign y0 = {a, 32'(-(a < b))}; assign y1 = {a, 32'(~(a < b))}; assign y2 = {a, {32{a < b}}}; endmodule
