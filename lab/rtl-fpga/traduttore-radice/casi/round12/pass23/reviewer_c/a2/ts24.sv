package q24; localparam X=5; typedef struct packed {logic [X-1:0] a;} st; endpackage package r24; localparam X=9; typedef struct packed {logic [X-1:0] a;} st; endpackage
module ts24(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q24::*; import r24::st; st v; assign v=a; assign y=v; assign e=a[8:0]; endmodule 
