package q6; typedef enum logic [3:0] {A=1} e1; endpackage package r6; typedef enum logic [3:0] {A=2} e2; endpackage
module ts6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q6::*; import r6::A; assign y=A; assign e=2; endmodule 
