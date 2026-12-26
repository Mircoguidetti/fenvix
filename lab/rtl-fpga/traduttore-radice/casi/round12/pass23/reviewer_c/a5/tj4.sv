module m4 #(parameter T=1)(output [63:0] o); assign o=T; endmodule
module tj4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [63:0] o; localparam A=4; m4 #(.T({A,A})) u(o); assign y=o; assign e=64'h400000004; endmodule 
