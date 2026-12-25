module dv(input clk, input [15:0] n, d, output logic [15:0] q); always_ff @(posedge clk) q <= n / d; endmodule
module j1(input clk, input [15:0] a, b, input [3:0] s, output logic [15:0] y, output logic [7:0] z, output logic [15:0] q, output logic e); // divisor that comes from a port tied to a constant
 dv u(.clk, .n(a), .d(16'd8), .q(y)); dv v(.clk, .n(b), .d(16'd10), .q(q)); assign z = a[7:0] % s; assign e = a / b == 1; endmodule
