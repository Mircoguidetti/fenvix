module c #(parameter [7:0] P=0)(input [7:0] a, output [7:0] o); assign o=a^P; endmodule
module t(input clk, input [7:0] a, output [7:0] y); localparam int T[4]='{1,2,3,4}; localparam logic [3:0] W=2; c #(.P(T[W[1:0]]+1)) u(a,y); endmodule
