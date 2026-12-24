//C clk=2
module b_neg(input signed [4:0] a, input signed [6:0] b, output signed [11:0] x, output [11:0] y, output signed [11:0] z, output [7:0] w); assign x = -a * b; assign y = {a, b} - a; assign z = (a > b) ? a : b; assign w = $unsigned(a) + b; endmodule
