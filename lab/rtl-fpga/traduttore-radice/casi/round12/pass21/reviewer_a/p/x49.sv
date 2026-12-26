 module m(output [31:0] g); parameter [15:0] P=0; assign g=P; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 m #(8'd200+8'd100) u(g); assign h=300;
endmodule
