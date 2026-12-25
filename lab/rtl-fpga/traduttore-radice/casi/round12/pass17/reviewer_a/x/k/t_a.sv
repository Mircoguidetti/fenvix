module lane #(parameter signed [31:0] D = 1) (input clk, input signed [31:0] x, output logic signed [31:0] y); wire signed [31:0] d = D; wire signed [31:0] s = 32'sh80000000; always_ff @(posedge clk) y <= (x[0] ? s : x) / d; endmodule
module lan2 #(parameter K = 1) (input clk, input [95:0] x, output logic [7:0] y); wire [6:0] k = K; wire [95:0] m = '1; always_ff @(posedge clk) y <= m[k +: 8] ^ x[7:0]; endmodule
module lan3 (input clk, input [6:0] k, input [95:0] x, output logic [7:0] y); wire [95:0] m = 96'h123456789abcdef123456789; always_ff @(posedge clk) y <= m[k +: 8] ^ x[7:0]; endmodule
module t_a(input clk, input [95:0] a, output [7:0] o, p); lan3 u1(clk, 7'd90, a, o); lan3 u2(clk, {1'b0, a[5:0]}, a, p); endmodule
