module h17_x_ops(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a[0] ? (a & 4'b1x01) : (a | 4'bx000); endmodule
