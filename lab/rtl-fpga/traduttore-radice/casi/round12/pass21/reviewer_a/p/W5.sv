 module lib(input clk, input [3:0] x, output logic [7:0] y); localparam logic [7:0] T[4]='{1,3,5,4}; assign y=T[x[1:0]]; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=a; assign h=a;
endmodule
