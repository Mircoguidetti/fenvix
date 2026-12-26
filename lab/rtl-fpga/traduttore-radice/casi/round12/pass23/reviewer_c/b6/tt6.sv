module p6 #(parameter A=0)(output [63:0] o); assign o=A; endmodule
module tt6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [63:0] o,q; p6 #(.A(-8'sd1)) u(o); p6 #(.A(8'hff)) v(q); assign y=o^q; assign e=64'hffffffffffffff00; endmodule 
