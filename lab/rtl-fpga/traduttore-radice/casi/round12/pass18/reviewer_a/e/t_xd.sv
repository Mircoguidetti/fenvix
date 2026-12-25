module t_xd(input clk, input en, input [7:0] a, output reg [7:0] y, z);
  reg e; always @(clk or en) if (!clk) e = en; wire g = clk & e; always @(posedge g) y <= a; always @(negedge g) z <= y;
endmodule
