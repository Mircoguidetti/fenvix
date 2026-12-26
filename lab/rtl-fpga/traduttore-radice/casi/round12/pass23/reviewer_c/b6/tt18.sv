module p18 #(parameter type T=int, parameter T V=-1)(output [63:0] o); assign o=V; endmodule
module tt18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [63:0] o; p18 #(.T(logic [7:0])) u(o); assign y=o; assign e=255; endmodule 
