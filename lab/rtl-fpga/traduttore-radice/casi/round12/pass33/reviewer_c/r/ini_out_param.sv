module r #(parameter I = 0)(input clk, input [3:0] d, output reg [3:0] q); initial q = I; always @(posedge clk) q <= d; endmodule
module t(input clk, input [3:0] d, output [7:0] q); r #(3) a(clk, d, q[3:0]); r #(5) b(clk, q[3:0], q[7:4]); endmodule
