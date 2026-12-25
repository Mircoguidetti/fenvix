module dv(input clk, input signed [31:0] a, b, input en, output logic signed [31:0] o, output signed [31:0] c); assign c = a / b; always_ff @(posedge clk) if (en) o <= a / b; endmodule
module dw(input clk, input signed [31:0] a, input en, output logic signed [31:0] o); wire signed [31:0] m = -1; always_ff @(posedge clk) if (en) o <= a / m; endmodule
module t_p3(input clk, input en, input signed [31:0] a, output signed [31:0] o, c); wire signed [31:0] y = -1; dv u(.clk, .en, .a(a[0] ? 32'sh80000000 : 5), .b(y), .o, .c); endmodule
