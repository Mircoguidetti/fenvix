module dv(input clk, input signed [31:0] a, b, input en, output logic signed [31:0] o, output signed [31:0] c); assign c = a / b; always_ff @(posedge clk) if (en) o <= a / b; endmodule
module dw(input clk, input signed [31:0] a, input en, output logic signed [31:0] o); wire signed [31:0] m = -1; always_ff @(posedge clk) if (en) o <= a / m; endmodule
module t_p1(input clk, input en, output signed [31:0] o, c); dv u(.clk, .en, .a(32'sh80000000), .b(-32'sd1), .o, .c); endmodule
module t_p2(input clk, input en, output signed [31:0] o, c); wire signed [31:0] x = 32'sh80000000, y = -1; dv u(.clk, .en, .a(x), .b(y), .o, .c); endmodule
module t_p3(input clk, input en, input signed [31:0] a, output signed [31:0] o, c); wire signed [31:0] y = -1; dv u(.clk, .en, .a(a[0] ? 32'sh80000000 : 5), .b(y), .o, .c); endmodule
module t_p4(input clk, input en, output signed [31:0] o); dw u(.clk, .en, .a(32'sh80000000), .o); endmodule
module t_p5(input clk, input en, output logic signed [31:0] o); wire signed [31:0] x = 32'sh80000000, y = -1; wire signed [31:0] z = x / y; always_ff @(posedge clk) if (en) o <= z; endmodule
module t_p6(input clk, input en, output logic signed [31:0] o); wire signed [31:0] x = 32'sh80000000, y = -1; wire signed [31:0] z = x % y; always_ff @(posedge clk) if (en) o <= z + 1; endmodule
module t_p7(input clk, input en, output logic signed [31:0] o); logic signed [31:0] y; initial y = -1; wire signed [31:0] x = 32'sh80000000; always_ff @(posedge clk) if (en) o <= x / y; endmodule
module t_p8(input clk, input en, input [31:0] a, output logic signed [31:0] o); wire signed [31:0] x = a[0] ? 32'sh80000000 : 32'sh80000000; wire signed [31:0] y = -1; always_ff @(posedge clk) if (en) o <= x / y; endmodule
module t_p9(input clk, input en, input [31:0] a, output logic signed [31:0] o); wire signed [31:0] y; assign y[15:0] = '1; assign y[31:16] = '1; wire signed [31:0] x = 32'sh80000000;always_ff @(posedge clk) if (en) o <= x / y; endmodule
module t_pa(input clk, input en, input [31:0] a, output logic signed [31:0] o); wire signed [31:0] y [2]; assign y[0] = -1; assign y[1] = 1; wire signed [31:0] x = 32'sh80000000;always_ff @(posedge clk) if (en) o <= x / y[0]; endmodule
module t_pb(input clk, input en, input [31:0] a, output logic signed [31:0] o); struct packed { logic signed [31:0] n, m; } y; assign y = {32'sh80000000, 32'hffffffff}; always_ff @(posedge clk) if (en) o <= y.n / y.m; endmodule
module t_pc(input clk, input en, input [31:0] a, output logic signed [31:0] o); logic signed [31:0] y, x; always_comb begin y = -1; x = 32'sh80000000; end always_ff @(posedge clk) if (en) o <= x / y; endmodule
