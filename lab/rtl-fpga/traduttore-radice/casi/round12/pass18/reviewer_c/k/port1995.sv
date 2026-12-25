module t(clk, a, b, o); input clk; input [3:0] a; input signed [3:0] b; output [5:0] o; reg [5:0] o; wire clk; always @(posedge clk) o <= a + b; endmodule
