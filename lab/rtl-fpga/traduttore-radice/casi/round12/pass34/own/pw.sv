module pw(input clk, input signed [63:0] c, output logic a, b, output [31:0] d, output e); assign a = 1 && (2 ** c); assign d = 2 ** c; assign b = |(2**c); assign e = (2 ** c) != 0; endmodule
