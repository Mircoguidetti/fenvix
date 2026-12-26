module p12 #(parameter A=2)(output [31:0] o); assign o=int'(A/4*4); endmodule
module tt12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o; p12 #(.A(2.0)) u(o); assign y=o; assign e=2; endmodule 
