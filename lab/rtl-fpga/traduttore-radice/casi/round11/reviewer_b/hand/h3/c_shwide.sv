//C -
module c_shwide(input [31:0] a, input [39:0] n, input [69:0] m, input signed [31:0] sa, output [31:0] y, output [31:0] z, output signed [31:0] w, output [69:0] v, output signed [69:0] u); assign y = a << n; assign z = a >> m; assign w = sa >>> n; assign v = m >> n; assign u = $signed(m) >>> m; endmodule
