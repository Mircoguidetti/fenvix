module p19 #(parameter A=8'd1)(output [63:0] o); assign o={A,8'd0}; endmodule module r19 #(parameter B=1)(output [63:0] o); p19 #(.A(B)) u(o); endmodule
module tt19(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [63:0] o; r19 u(o); assign y=o; assign e=256; endmodule 
