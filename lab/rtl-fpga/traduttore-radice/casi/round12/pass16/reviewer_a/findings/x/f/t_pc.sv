module dv(input clk, input signed [31:0] a, b, input en, output logic signed [31:0] o, output signed [31:0] c); assign c = a / b; always_ff @(posedge clk) if (en) o <= a / b; endmodule
module dw(input clk, input signed [31:0] a, input en, output logic signed [31:0] o); wire signed [31:0] m = -1; always_ff @(posedge clk) if (en) o <= a / m; endmodule
module t_pc(input clk, input en, input [31:0] a, output logic signed [31:0] o); logic signed [31:0] y, x; always_comb begin y = -1; x = 32'sh80000000; end always_ff @(posedge clk) if (en) o <= x / y; endmodule
