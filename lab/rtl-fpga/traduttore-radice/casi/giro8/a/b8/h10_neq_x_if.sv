module h10_neq_x_if(input clk, input v, input [3:0] a, output reg [3:0] q); always @(posedge clk) if (v !== 1'bx) q <= a; endmodule
