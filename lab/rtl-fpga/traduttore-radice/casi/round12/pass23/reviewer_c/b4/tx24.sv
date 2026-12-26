module q24 #(parameter A=1, parameter B='1)(output [63:0] o); assign o=B; endmodule
module tx24(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [63:0] o; q24 #(.A(2)) u(o); assign y=o; assign e=1; endmodule 
