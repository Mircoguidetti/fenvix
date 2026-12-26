
module tn9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef enum logic [15:0] {A=8'd200+8'd100,B} t; assign y=B; assign e=301; endmodule 
