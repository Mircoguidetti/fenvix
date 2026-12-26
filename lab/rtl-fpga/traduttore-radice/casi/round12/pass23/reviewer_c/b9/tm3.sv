package q3; localparam X=5; endpackage import q3::*; module qq3(output [7:0] o); localparam X=7; assign o=X; endmodule
module tm3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o; qq3 u(o); assign y={o,8'(X)}; assign e=16'h0705; endmodule 
