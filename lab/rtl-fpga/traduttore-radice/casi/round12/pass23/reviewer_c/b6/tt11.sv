module p11 #(parameter A=1)(output [31:0] o); assign o=A/2*2; endmodule
module tt11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o; p11 #(.A(3.0)) u(o); assign y=o; assign e=3; endmodule 
