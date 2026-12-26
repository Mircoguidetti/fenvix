module q16 #(parameter W=8, parameter [W-1:0] R={W{1'b1}})(output [W-1:0] q); assign q=R; endmodule
module tx16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [15:0] o; q16 #(.W(16)) u(o); assign y=o; assign e=16'hffff; endmodule 
