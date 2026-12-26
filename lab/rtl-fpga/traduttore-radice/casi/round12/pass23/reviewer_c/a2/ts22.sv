package q22; localparam X=5; endpackage
module ts22(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q22::*; wire [7:0] w=X; assign y=w; assign e=5; endmodule 
