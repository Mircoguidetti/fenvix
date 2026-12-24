module i08_eq_x_1(input clk, input a, output reg [3:0] q); always @(posedge clk) q <= (a == 1'bx) ? 4'd3 : (a != 1'bx) ? 4'd5 : 4'd9; endmodule
