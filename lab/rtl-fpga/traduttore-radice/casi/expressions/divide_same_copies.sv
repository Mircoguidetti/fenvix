module divide_same_copies(input clk, input [2:0] x, input [4:0] y, output [7:0] p, output [39:0] q);
 divide_same_copies_c #(8) a(clk, x, p); divide_same_copies_c #(40) b(clk, x, q);
endmodule
module divide_same_copies_c #(parameter W = 8)(input clk, input [2:0] x, output reg [W-1:0] p);
 always @(posedge clk) p <= x / x;
endmodule
