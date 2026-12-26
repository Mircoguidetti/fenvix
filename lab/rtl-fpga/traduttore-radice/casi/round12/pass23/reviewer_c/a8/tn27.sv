module xn27(output [7:0] o, input [7:0] d); assign o=d; endmodule
module tn27(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire signed [31:0] o; xn27 u(o,a[7:0]); assign y=o; assign e=a[7:0]; endmodule 
