module c #(parameter [7:0] P=0)(input [7:0] a, output [7:0] o); assign o=a^P; endmodule
module t(input clk, input [7:0] a, output [7:0] y); localparam logic [7:0] B=9; c #(.P({2{B[3:0]}}+4'd1)) u(a,y); endmodule
