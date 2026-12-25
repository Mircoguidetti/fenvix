//--- o1
module t(input clk, input [7:0] a, input [7:0] d, output logic [7:0] y); wire [2:0] i = a[2:0]; logic [7:0] m [8]; always_ff @(posedge clk) begin m[i] <= d; y <= m[i ^ 1]; end endmodule
//--- o2
module t(input clk, input [7:0] a, output logic [7:0] y); wire signed [7:0] k = 8'sh80, n = -8'sd1; always_ff @(posedge clk) y <= k / n + a; endmodule
//--- o3
module t(input clk, input signed [31:0] a, output logic signed [31:0] y, z); wire signed [31:0] n = -1; assign y = a / n; assign z = a % n; endmodule
//--- o4
module t(input clk, input signed [31:0] a, input s, output logic signed [31:0] y, z); wire signed [31:0] k = 32'h80000000; wire signed [31:0] n = s ? -1 : 3; assign y = k / n; assign z = k % n; endmodule
//--- o5
module t(input clk, input signed [31:0] a, input s, output logic signed [31:0] y, z); wire signed [31:0] k = 32'h80000000; logic signed [31:0] n; always_comb begin n = 3; for (int i = 0; i < 4; i++) if (a[i]) n = n - 2; end assign y = k / n; assign z = a % n; endmodule
//--- o6
module dv #(parameter W = 32)(input signed [W-1:0] a, b, output signed [W-1:0] q); assign q = (b == 0) ? -1 : (a == {1'b1, {(W-1){1'b0}}} && b == -1) ? a : a / b; endmodule
module t(input clk, input signed [31:0] a, b, output signed [31:0] y, z); dv u(a, b, y); dv v(32'h80000000, -32'sd1, z); endmodule
//--- o7
module t(input [127:0] a, input [2:0] s, output logic [31:0] y, z); wire [2:0] w = 3'd3; assign y = a[w*40 +: 32]; assign z = a[s*20 +: 32]; endmodule
//--- o8
module sh(input [99:0] a, input [6:0] n, output [15:0] y); assign y = a[n +: 16]; endmodule
module t(input [99:0] a, input [6:0] n, output [15:0] y, z, v); sh p(a, n, y); sh q(a, 7'd90, z); sh r(a, 7'd10, v); endmodule
//--- o9
module t(input clk, input [99:0] a, output logic [15:0] y, z); logic [6:0] n = 90; always_comb y = a[n +: 16]; always_ff @(posedge clk) z <= a[n -: 16] ^ y; endmodule
