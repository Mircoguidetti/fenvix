module f13_const_div0_cmp(input clk, input [7:0] a, output reg [7:0] q); function automatic [7:0] f(input [7:0] x, input [7:0] y); if (x / y == 0) f = 1; else f = 2; endfunction always @(posedge clk) q <= a + f(8'd9, 8'd0);
endmodule
