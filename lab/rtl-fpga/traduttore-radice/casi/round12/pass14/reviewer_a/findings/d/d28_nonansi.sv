module t(clk, a, o); input clk; input [7:0] a; output [7:0] o; reg [7:0] o; always @(posedge clk) o = a + o; endmodule
