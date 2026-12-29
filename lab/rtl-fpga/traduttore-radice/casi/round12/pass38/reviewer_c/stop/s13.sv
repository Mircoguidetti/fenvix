 module s13(input logic clk, rst_n, input logic [3:0] c, input logic [7:0] a, b, output logic [7:0] q); let mx(x,y) = x > y ? x : y; assign q = mx(a,b); endmodule
