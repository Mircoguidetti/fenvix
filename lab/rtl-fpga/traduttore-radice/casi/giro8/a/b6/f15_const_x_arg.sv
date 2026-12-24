module f15_const_x_arg(input clk, input [7:0] a, output reg [7:0] q); function automatic [7:0] f(input [7:0] x); if (x == 0) f = 1; else f = 2; endfunction always @(posedge clk) q <= a + f(8'bx);
endmodule
