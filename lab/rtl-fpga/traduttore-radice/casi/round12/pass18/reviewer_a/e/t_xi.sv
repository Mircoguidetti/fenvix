module t_xi(input clk, input [3:0] a, b, input s, output [7:0] y, z);
  wire x1, x2; and #1 (x1, a[0], b[0], s); xnor (x2, a[1], b[1], s); assign y = {x1, x2}; nand n[1:0](z[1:0], a[3:2], b[1:0]); assign z[7:2] = 0;
endmodule
