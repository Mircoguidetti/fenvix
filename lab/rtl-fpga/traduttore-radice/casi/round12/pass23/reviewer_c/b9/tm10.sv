package q10; typedef enum logic [1:0] {A=1,B=2} t; endpackage
module tm10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef enum logic [1:0] {A=3,B=0} t; q10::t v; t w; assign v=q10::B; assign w=B; assign y={v,w,q10::A,A}; assign e=8'b10_00_01_11; endmodule 
