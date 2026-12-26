
module tj9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; typedef enum {X0=5} t; localparam T={A,X0}; assign y=T; assign e=64'h400000005; endmodule 
