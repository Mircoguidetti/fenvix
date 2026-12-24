module b09_x_in_cond_comb(input clk, input s, input [3:0] a, output reg [4:0] q);
reg [3:0] t; always @* begin t = 4'bx; if (s) t = a; end always @(posedge clk) q <= t + 1;
endmodule
