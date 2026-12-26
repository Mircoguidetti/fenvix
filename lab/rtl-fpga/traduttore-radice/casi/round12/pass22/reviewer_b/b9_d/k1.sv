module c #(parameter [7:0] P=0)(input [7:0] a, output [7:0] o); assign o=a^P; endmodule
module t(input clk, input [7:0] a, output [7:0] y); typedef struct packed {logic [3:0] h; logic [3:0] l;} st; localparam logic [7:0] B=9; c #(.P(st'(B))) u(a,y); endmodule
