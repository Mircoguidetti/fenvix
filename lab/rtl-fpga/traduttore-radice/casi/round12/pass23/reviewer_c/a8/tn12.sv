interface in12 #(parameter logic [15:0] P=0); logic [15:0] v; assign v=P; endinterface
module tn12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); in12 #(.P(8'd200+8'd100)) u(); assign y=u.v; assign e=300; endmodule 
