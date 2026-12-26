module c #(parameter [7:0] P=0)(input [7:0] a, output [7:0] o); assign o=a^P; endmodule
module t(input clk, input [7:0] a, output [7:0] y); localparam logic [3:0][7:0] V=32'h01020304; c #(.P(V[1][2]+V[2])) u(a,y); endmodule
