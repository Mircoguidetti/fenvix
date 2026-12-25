module t_i1(input clk, input signed [31:0] a, output logic signed [31:0] o); struct packed { logic signed [31:0] n, m; } y; assign y = {32'sh80000000, 32'hffffffff}; assign o = y.n / y.m; endmodule
module t_i2(input clk, input signed [31:0] a, output logic signed [31:0] o); wire signed [31:0] n; wire signed [31:0] m; assign {n, m} = {32'sh80000000, 32'hffffffff}; assign o = n / m; endmodule
module t_i3(input clk, input signed [31:0] a, output logic signed [31:0] o); wire [63:0] c = {32'sh80000000, 32'hffffffff}; assign o = $signed(c[63:32]) / $signed(c[31:0]); endmodule
module t_i4(input clk, input signed [31:0] a, output logic signed [31:0] o); wire signed [31:0] n [2]; assign n[0] = 32'sh80000000; assign n[1] = -1; assign o = n[0] / n[1]; endmodule
module t_i5(input clk, input signed [31:0] a, output logic signed [31:0] o); wire [31:0] c = '1; wire signed [31:0] n = {~c[0], c[31:1]} + 1; assign o = n / $signed(c); endmodule
module t_i6(input clk, input signed [31:0] a, output logic signed [31:0] o); logic signed [31:0] n; always_comb begin n = 32'h40000000; n = n << 1; end wire signed [31:0] m = -1; assign o = n / m; endmodule
module t_i7(input clk, input signed [31:0] a, output logic signed [31:0] o); wire signed [31:0] n = 32'h40000000; wire signed [31:0] n2 = ~(n - 1) ^ (n) ; wire signed [31:0] m = ~(n & 0); assign o = n2 / m; endmodule
module t_i8(input clk, input signed [63:0] a, output logic signed [63:0] o); wire signed [63:0] m; assign m[63:0] = '1; wire signed [63:0] n = 64'h8000000000000000; assign o = n / m; endmodule
