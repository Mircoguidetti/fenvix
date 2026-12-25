module dv(input clk, input signed [31:0] a, b, input en, output logic signed [31:0] o, output signed [31:0] c); assign c = a / b; always_ff @(posedge clk) if (en) o <= a / b; endmodule
module dw(input clk, input signed [31:0] a, input en, output logic signed [31:0] o); wire signed [31:0] m = -1; always_ff @(posedge clk) if (en) o <= a / m; endmodule
module t_pb(input clk, input en, input [31:0] a, output logic signed [31:0] o); struct packed { logic signed [31:0] n, m; } y; assign y = {32'sh80000000, 32'hffffffff}; always_ff @(posedge clk) if (en) o <= y.n / y.m; endmodule
