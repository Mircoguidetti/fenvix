module c3(input signed [7:0] a, b, input [2:0] s, output [15:0] y, z, u, output signed [15:0] v, w, x);
 assign y = {a} * b; assign z = a[7:0] * b; assign u = (a * b) >>> s; assign v = s[0] ? a*b : 16'd0; assign w = a + (b >>> s) + 1'b1; assign x = -a[3:0] + b;
endmodule
