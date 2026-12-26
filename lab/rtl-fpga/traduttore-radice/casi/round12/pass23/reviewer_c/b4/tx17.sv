module q17 #(parameter W=8, parameter [W-1:0] R='1)(output [W-1:0] q); assign q=R; endmodule
module tx17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [0:0] o; q17 #(.W(1),.R(1)) u(o); assign y=o; assign e=1; endmodule 
