module p20 #(parameter int A=8'd200)(output [63:0] o); assign o=A; endmodule
module tt20(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [63:0] o; p20 #(.A(8'sd200)) u(o); assign y=o; assign e=64'hffffffffffffffc8; endmodule 
