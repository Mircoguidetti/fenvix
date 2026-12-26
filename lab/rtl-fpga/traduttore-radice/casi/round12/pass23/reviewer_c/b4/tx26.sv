module q26 #(parameter logic [3:0] A='1)(output [3:0] o); assign o=A; endmodule
module tx26(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [3:0] o,o2; q26 u(o); q26 #(.A('1)) v(o2); assign y={o,o2}; assign e=8'hff; endmodule 
