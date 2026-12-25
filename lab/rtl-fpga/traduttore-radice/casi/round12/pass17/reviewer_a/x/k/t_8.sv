module lane #(parameter signed [31:0] D = 1) (input clk, input signed [31:0] x, output logic signed [31:0] y); wire signed [31:0] d = D; wire signed [31:0] s = 32'sh80000000; always_ff @(posedge clk) y <= (x[0] ? s : x) / d; endmodule
module t_8(input clk, input signed [31:0] a, output signed [31:0] o, p); lane #(-1) u1(clk, a, o); lane #(3) u2(clk, a, p); endmodule
