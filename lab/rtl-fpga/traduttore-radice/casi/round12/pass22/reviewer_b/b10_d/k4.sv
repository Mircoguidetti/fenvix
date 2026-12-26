module c #(parameter P=0)(input [7:0] a, output [7:0] o); typedef logic [3:0] b_t; assign o=a^b_t'(P); endmodule
module t(input clk, input [7:0] a, output [7:0] y); typedef logic [7:0] b_t; localparam logic [7:0] B=9; c #(.P(b_t'(B))) u(a,y); endmodule
