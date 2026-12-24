module f14_const_oob(input clk, input [7:0] a, output reg [7:0] q); function automatic [7:0] f(input [7:0] x, input [3:0] y); if (!x[y]) f = 1; else f = 2; endfunction always @(posedge clk) q <= a + f(8'd9, 4'd9);
endmodule
