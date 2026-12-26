module q9 #(int A=3, B=A*2, logic [7:0] C=B)(output [23:0] o); assign o={8'(A),8'(B),C}; endmodule
module tx9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [23:0] o; q9 #(.A(5)) u(o); assign y=o; assign e=24'h050a0a; endmodule 
