module p7 #(parameter A=0)(output [7:0] o); assign o=$bits(A); endmodule
module tt7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o,q,r; p7 #(.A(4'd3)) u(o); p7 #(.A(3)) v(q); p7 #(.A(9'd3)) w(r); assign y={o,q,r}; assign e=24'h042009; endmodule 
