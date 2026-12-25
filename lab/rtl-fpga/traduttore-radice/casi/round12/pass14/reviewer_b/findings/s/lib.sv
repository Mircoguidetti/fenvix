module t_lib(input clk, input a, output reg q); //CLK clk=2
always @(posedge clk) q <= a; endmodule
module notused(input x, y, output reg z, output w); always @(x) z = x; assign w = y ? x : 1'bz; endmodule
