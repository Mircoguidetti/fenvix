module xn10 #(parameter logic [15:0] P[2]='{0,0})(output [31:0] o); assign o={P[0],P[1]}; endmodule
module tn10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o; xn10 #(.P('{8'd200+8'd100,~8'd0})) u(o); assign y=o; assign e={16'd300,16'hffff}; endmodule 
