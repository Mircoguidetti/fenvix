//C clk=2
module leaf(input clk, input [3:0] d); reg [3:0] st; always @(posedge clk) st <= st + d; function [3:0] get(input x); get = x ? st : ~st; endfunction endmodule
module a_hier(input clk, input [3:0] d, input x, output [3:0] q, output [3:0] r); leaf l1(clk, d); leaf l2(clk, l1.st); assign q = l2.st; assign r = l1.get(x); endmodule
