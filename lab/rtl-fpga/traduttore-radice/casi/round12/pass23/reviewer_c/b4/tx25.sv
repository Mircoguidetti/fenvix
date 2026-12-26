module q25 #(parameter logic [3:0] A='1)(output [3:0] o); assign o=A; endmodule module r25 #(parameter logic [3:0] A='1)(output [3:0] o); q25 #(.A(A)) u(o); endmodule
module tx25(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [3:0] o; r25 #(.A(3)) u(o); assign y=o; assign e=3; endmodule 
