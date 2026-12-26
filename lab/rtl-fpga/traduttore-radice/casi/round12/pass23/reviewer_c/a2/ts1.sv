package q1; typedef enum logic [1:0] {IDLE=1,RUN=2} st; endpackage
module ts1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q1::*; assign y=IDLE; typedef enum logic [1:0] {IDLE=3,GO=0} t; assign e=3; endmodule 
