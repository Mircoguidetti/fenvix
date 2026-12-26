module c(input [7:0] x, a, output [7:0] y); assign y = x == 8'hf ? a : ~a; endmodule
module t_s1_125(input clk, input [7:0] a, b, output logic [7:0] o); logic [15:0] k = 16'hf731; logic [7:0] z = 0; logic [4:0] p = 13; logic signed [7:0] mn = 8'h80, m1 = 8'hff; logic [7:0] ar [3] = '{8'h11, 8'h22, 8'hff}; logic [3:0] ix = 3;
 always_ff @(posedge clk) if (((z == 0 ? b / z : a)) == 8'hf) o <= a; else o <= b; endmodule
