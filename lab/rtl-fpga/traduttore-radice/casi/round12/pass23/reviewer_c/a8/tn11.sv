typedef struct packed {logic [15:0] h,l;} s11; module xn11 #(parameter s11 P=0)(output [31:0] o); assign o=P; endmodule
module tn11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o; xn11 #(.P('{h:8'd200+8'd100,l:~8'd0})) u(o); assign y=o; assign e={16'd300,16'hffff}; endmodule 
