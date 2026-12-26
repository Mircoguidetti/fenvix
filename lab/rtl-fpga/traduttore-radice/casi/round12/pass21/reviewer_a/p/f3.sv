 module m #(parameter [3:0] S=0)(input [3:0] a, output logic [31:0] g); always_comb if (a==S) g=1; else g=0; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 m u(a[3:0],g); defparam u.S=4'b1x00; assign h=0;
endmodule
