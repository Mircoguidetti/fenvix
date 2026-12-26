package p; typedef struct packed {logic [3:0] h; logic [3:0] l;} st; endpackage
module c #(parameter p::st P='0)(input [7:0] a, output [7:0] o); assign o=a^P; endmodule
module t(input clk, input [7:0] a, output [7:0] y); c #(.P(p::st'(8'h12))) u(a,y); endmodule
