module n20(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 let mx(x, y) = x > y ? x : y; assign q = mx(a, b); assign o = mx(s, t);
endmodule
