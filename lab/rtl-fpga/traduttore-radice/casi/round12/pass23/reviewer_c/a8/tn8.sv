
module tn8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam logic [15:0] P[2]='{8'd200+8'd100,~8'd0}; assign y={P[0],P[1]}; assign e={16'd300,16'hffff}; endmodule 
