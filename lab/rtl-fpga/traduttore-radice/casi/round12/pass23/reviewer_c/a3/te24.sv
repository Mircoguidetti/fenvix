
module te24(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=3; default f=0; endcase endfunction typedef enum logic [3:0] {Q0=f(4'd9),Q1} t; assign y=Q1; assign e=4; endmodule 
